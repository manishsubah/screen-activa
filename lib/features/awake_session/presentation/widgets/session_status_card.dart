import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/app/theme/app_theme.dart';
import 'package:screen_activa/core/utils/duration_formatter.dart';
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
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

    final activeGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0x38F59E0B),
              AppTheme.darkSurface,
            ],
            stops: [0.0, 0.7],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFBEB),
              AppTheme.lightSurface,
            ],
            stops: [0.0, 0.75],
          );

    final borderColor = isActive
        ? colorScheme.primary.withValues(alpha: isDark ? 0.32 : 0.45)
        : colorScheme.outlineVariant;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: isActive ? activeGradient : null,
        color: isActive
            ? null
            : (isDark ? AppTheme.darkSurface : AppTheme.lightSurface),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stateTag,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: isActive
                      ? (isDark ? AppTheme.amberBright : AppTheme.amberDeep)
                      : colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                endsAtText,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Consumer(
            builder: (context, ref, _) => Text(
              ref.watch(awakeSessionProvider.select(_timerText)),
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.4,
                height: 1.05,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: isActive
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitleText,
            style: TextStyle(
              fontSize: 12,
              color: isActive
                  ? colorScheme.onSurface.withValues(alpha: 0.8)
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(_segmentCount, (index) {
              final lit = index < session.litSegments;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 6,
                  margin: EdgeInsets.only(
                    right: index == _segmentCount - 1 ? 0 : 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: lit
                        ? colorScheme.primary
                        : colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onToggle,
              icon: Icon(
                isActive ? Icons.stop_rounded : Icons.bolt_rounded,
                size: 18,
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
