import 'package:flutter/material.dart';

import 'package:screen_activa/app/theme/app_theme.dart';
import 'package:screen_activa/core/utils/duration_formatter.dart';
import 'package:screen_activa/features/awake_session/domain/awake_session.dart';

class SessionStatusCard extends StatelessWidget {
  const SessionStatusCard({
    super.key,
    required this.session,
    required this.onToggle,
  });

  final AwakeSession session;
  final VoidCallback onToggle;

  static const int _segmentCount = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isActive = session.isActive;

    final stateTag = isActive
        ? 'AWAKE · ${session.mode.label.toUpperCase()}'
        : (session.pausedByBatteryGuard
            ? 'PAUSED · BATTERY GUARD'
            : 'STANDBY');

    final endsAtText = _formatEndTime(context, session.endsAt, isActive);

    final timerText = isActive
        ? (session.remaining != null
            ? DurationFormatter.formatCountdown(session.remaining!)
            : DurationFormatter.formatCountdown(session.elapsed))
        : 'OFF';

    final subtitleText = isActive
        ? 'Display sleep & screen lock prevented'
        : (session.pausedByBatteryGuard
            ? 'Resume when battery rises above threshold'
            : 'Screen will sleep normally');

    final progress = isActive ? (session.progress ?? 1.0).clamp(0.0, 1.0) : 0.0;
    final litSegments = isActive
        ? (progress * _segmentCount).round().clamp(1, _segmentCount)
        : 0;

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
          Text(
            timerText,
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
              final lit = index < litSegments;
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
