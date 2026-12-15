import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      final now = DateTime.now();
      state = AwakeSession(
        isActive: true,
        mode: mode,
        startedAt: now,
      );
      _startTicker();
      await _syncTray();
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
      final now = DateTime.now();
      state = AwakeSession(
        isActive: true,
        mode: SessionMode.countdown,
        startedAt: now,
        endsAt: now.add(duration),
        targetDuration: duration,
        remaining: duration,
      );
      _startTicker();
      await _syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  Future<void> startUntil(DateTime targetTime) async {
    final now = DateTime.now();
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
      await _syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  Future<void> pauseForBatteryGuard() async {
    if (!state.isActive) {
      return;
    }
    _stopTicker();
    try {
      await _wakeLock.disable();
    } on AppException {
      // Best-effort disable when battery guard triggers.
    }
    state = const AwakeSession.inactive().copyWith(
      pausedByBatteryGuard: true,
    );
    await _syncTray();
  }

  Future<void> stop() async {
    _stopTicker();
    try {
      await _wakeLock.disable();
      state = const AwakeSession.inactive();
      await _syncTray();
    } on AppException catch (error) {
      state = state.copyWith(errorMessage: error.message);
    }
  }

  void _startTicker() {
    _stopTicker();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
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
    final now = DateTime.now();
    final elapsed = now.difference(state.startedAt!);

    if (state.endsAt != null) {
      final remaining = state.endsAt!.difference(now);
      if (remaining <= Duration.zero) {
        await stop();
        return;
      }
      state = state.copyWith(
        elapsed: elapsed,
        remaining: remaining,
        clearError: true,
      );
      if (remaining.inSeconds % 30 == 0) {
        await _syncTray();
      }
      return;
    }

    state = state.copyWith(
      elapsed: elapsed,
      clearError: true,
    );
  }

  Future<void> _syncTray() async {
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
