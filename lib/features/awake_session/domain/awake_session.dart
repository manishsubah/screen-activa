import 'package:flutter/foundation.dart';

import 'package:screen_activa/features/awake_session/domain/session_mode.dart';

@immutable
final class AwakeSession {
  const AwakeSession({
    required this.isActive,
    required this.mode,
    this.startedAt,
    this.endsAt,
    this.targetDuration,
    this.elapsed = Duration.zero,
    this.remaining,
    this.pausedByBatteryGuard = false,
    this.stoppedByUserAt,
    this.errorMessage,
  });

  const AwakeSession.inactive({this.stoppedByUserAt})
      : isActive = false,
        mode = SessionMode.indefinite,
        startedAt = null,
        endsAt = null,
        targetDuration = null,
        elapsed = Duration.zero,
        remaining = null,
        pausedByBatteryGuard = false,
        errorMessage = null;

  final bool isActive;
  final SessionMode mode;
  final DateTime? startedAt;
  final DateTime? endsAt;
  final Duration? targetDuration;
  final Duration elapsed;
  final Duration? remaining;
  final bool pausedByBatteryGuard;

  /// When the user explicitly ended the last session, or null if it ended on
  /// its own. Lets the schedule respect a manual stop.
  final DateTime? stoppedByUserAt;
  final String? errorMessage;

  double? get progress {
    if (!isActive || targetDuration == null || remaining == null) {
      return null;
    }
    final totalSeconds = targetDuration!.inSeconds;
    if (totalSeconds <= 0) {
      return 1;
    }
    final remainingSeconds = remaining!.inSeconds.clamp(0, totalSeconds);
    return 1 - (remainingSeconds / totalSeconds);
  }

  AwakeSession copyWith({
    bool? isActive,
    SessionMode? mode,
    DateTime? startedAt,
    DateTime? endsAt,
    Duration? targetDuration,
    Duration? elapsed,
    Duration? remaining,
    bool? pausedByBatteryGuard,
    String? errorMessage,
    bool clearEndsAt = false,
    bool clearTargetDuration = false,
    bool clearRemaining = false,
    bool clearError = false,
  }) {
    return AwakeSession(
      isActive: isActive ?? this.isActive,
      mode: mode ?? this.mode,
      startedAt: startedAt ?? this.startedAt,
      endsAt: clearEndsAt ? null : (endsAt ?? this.endsAt),
      targetDuration:
          clearTargetDuration ? null : (targetDuration ?? this.targetDuration),
      elapsed: elapsed ?? this.elapsed,
      remaining: clearRemaining ? null : (remaining ?? this.remaining),
      pausedByBatteryGuard: pausedByBatteryGuard ?? this.pausedByBatteryGuard,
      stoppedByUserAt: stoppedByUserAt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AwakeSession &&
            other.isActive == isActive &&
            other.mode == mode &&
            other.startedAt == startedAt &&
            other.endsAt == endsAt &&
            other.targetDuration == targetDuration &&
            other.elapsed == elapsed &&
            other.remaining == remaining &&
            other.pausedByBatteryGuard == pausedByBatteryGuard &&
            other.stoppedByUserAt == stoppedByUserAt &&
            other.errorMessage == errorMessage);
  }

  @override
  int get hashCode => Object.hash(
        isActive,
        mode,
        startedAt,
        endsAt,
        targetDuration,
        elapsed,
        remaining,
        pausedByBatteryGuard,
        stoppedByUserAt,
        errorMessage,
      );
}
