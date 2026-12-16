import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/errors/app_exception.dart';
import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/core/services/tray_service.dart';
import 'package:screen_activa/core/services/wake_lock_service.dart';
import 'package:screen_activa/core/utils/duration_formatter.dart';
import 'package:screen_activa/features/awake_session/domain/awake_session.dart';
import 'package:screen_activa/features/awake_session/domain/session_mode.dart';

final awakeSessionProvider =
    NotifierProvider<AwakeSessionNotifier, AwakeSession>(
  AwakeSessionNotifier.new,
);

class AwakeSessionNotifier extends Notifier<AwakeSession> {
  Timer? _ticker;

  WakeLockService get _wakeLock => ref.read(wakeLockServiceProvider);
  TrayService get _tray => ref.read(trayServiceProvider);

  DateTime _now() => ref.read(clockProvider)();

  @override
  AwakeSession build() {
    ref.onDispose(_stopTicker);
    return const AwakeSession.inactive();
  }

  Future<void> toggleIndefinite() async {
    if (state.isActive) {
      await stop();
    } else {
      await startIndefinite();
    }
  }

  Future<void> startIndefinite({SessionMode mode = SessionMode.indefinite}) async {
    try {
      await _wakeLock.enable();
      final now = _now();
      state = AwakeSession(
        isActive: true,
        mode: mode,
        startedAt: now,
      );
      _startTicker();
      await syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  Future<void> startCountdown(Duration duration) async {
    if (duration <= Duration.zero) {
      return;
    }
    try {
      await _wakeLock.enable();
      final now = _now();
      state = AwakeSession(
        isActive: true,
        mode: SessionMode.countdown,
        startedAt: now,
        endsAt: now.add(duration),
        targetDuration: duration,
        remaining: duration,
      );
      _startTicker();
      await syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  Future<void> startUntil(DateTime targetTime) async {
    final now = _now();
    final remaining = targetTime.difference(now);
    if (remaining <= Duration.zero) {
      return;
    }
    try {
      await _wakeLock.enable();
      state = AwakeSession(
        isActive: true,
        mode: SessionMode.untilTime,
        startedAt: now,
        endsAt: targetTime,
        targetDuration: remaining,
        remaining: remaining,
      );
      _startTicker();
      await syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  /// Pauses the session, keeping its details so it can be resumed later.
  ///
  /// If the wake lock cannot be released the session stays active, so the UI
  /// never claims the screen can sleep while it is still held awake.
  Future<void> pauseForBatteryGuard() async {
    if (!state.isActive) {
      return;
    }
    try {
      await _wakeLock.disable();
      _stopTicker();
      state = state.copyWith(
        isActive: false,
        pausedByBatteryGuard: true,
        clearError: true,
      );
      await syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  /// Continues a session paused by [pauseForBatteryGuard].
  ///
  /// Expired timers are discarded, and scheduled sessions are handed back to
  /// the schedule, which restarts them only if it is still within its hours.
  Future<void> resumeFromBatteryGuard() async {
    final paused = state;
    if (!paused.pausedByBatteryGuard) {
      return;
    }
    final now = _now();
    final endsAt = paused.endsAt;
    final isExpired = endsAt != null && !endsAt.isAfter(now);
    if (isExpired || paused.mode == SessionMode.scheduled) {
      state = const AwakeSession.inactive();
      await syncTray();
      return;
    }
    try {
      await _wakeLock.enable();
      if (state != paused) {
        // The user started or stopped a session in the meantime.
        return;
      }
      state = paused.copyWith(
        isActive: true,
        pausedByBatteryGuard: false,
        remaining: endsAt?.difference(now),
        clearError: true,
      );
      _startTicker();
      await syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  /// Ends the session. Pass [byUser] as false when it ends automatically.
  ///
  /// The ticker keeps running until the wake lock is released, so an expired
  /// timer retries if releasing fails.
  Future<void> stop({bool byUser = true}) async {
    try {
      await _wakeLock.disable();
      _stopTicker();
      state = AwakeSession.inactive(stoppedByUserAt: byUser ? _now() : null);
      await syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  void _startTicker() {
    _stopTicker();
    _ticker = Timer.periodic(AppConstants.sessionTickInterval, (_) {
      unawaited(_onTick());
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _onTick() async {
    if (!state.isActive || state.startedAt == null) {
      return;
    }
    final now = _now();
    final elapsed = now.difference(state.startedAt!);

    if (state.endsAt != null) {
      final remaining = state.endsAt!.difference(now);
      if (remaining <= Duration.zero) {
        await stop(byUser: false);
        return;
      }
      state = state.copyWith(
        elapsed: elapsed,
        remaining: remaining,
      );
      if (remaining.inSeconds %
              AppConstants.trayRefreshInterval.inSeconds ==
          0) {
        await syncTray();
      }
      return;
    }

    state = state.copyWith(
      elapsed: elapsed,
    );
  }

  /// Pushes the current session status to the tray.
  Future<void> syncTray() async {
    final summary = _buildTraySummary();
    await _tray.updateStatus(
      isActive: state.isActive,
      statusSummary: summary,
    );
  }

  String _buildTraySummary() {
    if (state.pausedByBatteryGuard) {
      return 'Paused (Battery Guard)';
    }
    if (!state.isActive) {
      return 'Inactive';
    }
    if (state.remaining != null) {
      return 'Active (${DurationFormatter.formatCountdown(state.remaining!)} left)';
    }
    return 'Active (${state.mode.label})';
  }
}
