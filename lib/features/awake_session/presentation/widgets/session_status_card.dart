import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/core/utils/duration_formatter.dart';
import 'package:screen_activa/design_system/design_system.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/awake_session/domain/awake_session.dart';

class SessionStatusCard extends ConsumerWidget {
  const SessionStatusCard({
    super.key,
    required this.onToggle,
  });

  final VoidCallback onToggle;

  static const int _segmentCount = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    // Everything here except the timer text, which rebuilds on its own.
    final session = ref.watch(
      awakeSessionProvider.select(
        (session) => (
          isActive: session.isActive,
          mode: session.mode,
          endsAt: session.endsAt,
          pausedByBatteryGuard: session.pausedByBatteryGuard,
          litSegments: _litSegments(session),
        ),
      ),
    );
    final isActive = session.isActive;

    final stateTag = isActive
        ? 'AWAKE · ${session.mode.label.toUpperCase()}'
        : (session.pausedByBatteryGuard
            ? 'PAUSED · BATTERY GUARD'
            : 'STANDBY');

    final endsAtText = _formatEndTime(context, session.endsAt, isActive);

    final subtitleText = isActive
        ? 'Display sleep & screen lock prevented'
        : (session.pausedByBatteryGuard
            ? 'Resumes automatically when power recovers'
            : 'Screen will sleep normally');

    return AnimatedContainer(
      duration: AppMotion.slow,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.huge,
        AppSpacing.huge,
        AppSpacing.huge,
        AppSpacing.xxxl,
      ),
      decoration: BoxDecoration(
        borderRadius: AppRadius.xl,
        gradient: isActive ? colorScheme.sessionGradient : null,
        color: isActive ? null : colorScheme.card,
        border: Border.all(
          color: isActive
              ? colorScheme.sessionBorder
              : colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stateTag,
                style: AppTextStyles.overlineStrong.copyWith(
                  color: isActive
                      ? colorScheme.accentText
                      : colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                endsAtText,
                style: AppTextStyles.caption.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontFeatures: AppTextStyles.tabularFigures,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Consumer(
            builder: (context, ref, _) => Text(
              ref.watch(awakeSessionProvider.select(_timerText)),
              style: AppTextStyles.timer.copyWith(
                color: isActive
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitleText,
            style: AppTextStyles.caption.copyWith(
              color: isActive
                  ? colorScheme.textSoft
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SegmentedProgressBar(
            segmentCount: _segmentCount,
            litSegments: session.litSegments,
          ),
          const SizedBox(height: AppSpacing.xxxl),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onToggle,
              icon: Icon(
                isActive ? Icons.stop_rounded : Icons.bolt_rounded,
                size: AppSize.iconMd,
              ),
              label: Text(
                isActive ? 'Deactivate' : 'Keep Awake Indefinitely',
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _timerText(AwakeSession session) {
    if (!session.isActive) {
      return 'OFF';
    }
    return DurationFormatter.formatCountdown(
      session.remaining ?? session.elapsed,
    );
  }

  static int _litSegments(AwakeSession session) {
    if (!session.isActive) {
      return 0;
    }
    final progress = (session.progress ?? 1.0).clamp(0.0, 1.0);
    return (progress * _segmentCount).round().clamp(1, _segmentCount);
  }

  String _formatEndTime(
    BuildContext context,
    DateTime? endTime,
    bool isActive,
  ) {
    if (!isActive) {
      return 'Ready';
    }
    if (endTime == null) {
      return 'No end time';
    }
    final formatted = TimeOfDay.fromDateTime(endTime).format(context);
    return 'Ends at $formatted';
  }
}
