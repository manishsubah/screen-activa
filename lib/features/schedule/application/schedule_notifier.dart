import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/core/services/storage_service.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/awake_session/domain/session_mode.dart';
import 'package:screen_activa/features/schedule/domain/work_schedule.dart';

final scheduleProvider = NotifierProvider<ScheduleNotifier, WorkSchedule>(
  ScheduleNotifier.new,
);

class ScheduleNotifier extends Notifier<WorkSchedule> {
  static const String _storageKey = 'work_schedule_v1';
  Timer? _evaluator;
  DateTime? _enabledAt;

  StorageService get _storage => ref.read(storageServiceProvider);

  @override
  WorkSchedule build() {
    ref.onDispose(_stopEvaluator);
    // Deferred because it needs the state returned below.
    unawaited(Future<void>.microtask(evaluateNow));
    _startEvaluator();
    return _readSaved();
  }

  Future<void> setEnabled(bool enabled) async {
    if (enabled) {
      _enabledAt = ref.read(clockProvider)();
    }
    state = state.copyWith(enabled: enabled);
    await _persist();
    await evaluateNow();
  }

  Future<void> setStartTime(TimeOfDay time) async {
    state = state.copyWith(startTime: time);
    await _persist();
    await evaluateNow();
  }

  Future<void> setEndTime(TimeOfDay time) async {
    state = state.copyWith(endTime: time);
    await _persist();
    await evaluateNow();
  }

  Future<void> toggleWeekday(int weekday) async {
    final updated = Set<int>.from(state.weekdays);
    if (updated.contains(weekday)) {
      if (updated.length == 1) {
        return;
      }
      updated.remove(weekday);
    } else {
      updated.add(weekday);
    }
    state = state.copyWith(weekdays: updated);
    await _persist();
    await evaluateNow();
  }

  Future<void> evaluateNow() async {
    final session = ref.read(awakeSessionProvider);
    final sessionNotifier = ref.read(awakeSessionProvider.notifier);
    final windowStart = state.windowStart(ref.read(clockProvider)());
    final within = windowStart != null;

    if (within &&
        _isStoppedForWindow(session.stoppedByUserAt, windowStart)) {
      return;
    }
    if (within && !session.isActive && !session.pausedByBatteryGuard) {
      await sessionNotifier.startIndefinite(mode: SessionMode.scheduled);
    } else if (!within && session.isActive && session.mode == SessionMode.scheduled) {
      await sessionNotifier.stop(byUser: false);
    }
  }

  /// Whether the user's last stop still applies to the current window.
  /// Turning the schedule on again overrides an earlier stop.
  bool _isStoppedForWindow(DateTime? stoppedAt, DateTime windowStart) {
    if (stoppedAt == null || stoppedAt.isBefore(windowStart)) {
      return false;
    }
    final enabledAt = _enabledAt;
    return enabledAt == null || stoppedAt.isAfter(enabledAt);
  }

  WorkSchedule _readSaved() {
    try {
      final raw = _storage.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        return WorkSchedule.fromJson(raw);
      }
    } catch (_) {
      // Ignore malformed stored schedule and keep defaults.
    }
    return const WorkSchedule.defaults();
  }

  Future<void> _persist() async {
    await _storage.setString(_storageKey, state.toJson());
  }

  void _startEvaluator() {
    _stopEvaluator();
    _evaluator = Timer.periodic(AppConstants.scheduleCheckInterval, (_) {
      unawaited(evaluateNow());
    });
  }

  void _stopEvaluator() {
    _evaluator?.cancel();
    _evaluator = null;
  }
}
