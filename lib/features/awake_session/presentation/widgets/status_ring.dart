import 'package:flutter/material.dart';

import 'package:screen_activa/core/utils/duration_formatter.dart';
import 'package:screen_activa/features/awake_session/domain/awake_session.dart';

class StatusRing extends StatelessWidget {
  const StatusRing({
    super.key,
    required this.session,
    required this.onToggle,
  });

  final AwakeSession session;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isActive = session.isActive;

    final primaryLabel = isActive
        ? (session.remaining != null
            ? DurationFormatter.formatCountdown(session.remaining!)
            : DurationFormatter.formatCountdown(session.elapsed))
        : 'OFF';

    final secondaryLabel = isActive
        ? (session.remaining != null
            ? '${session.mode.label} remaining'
            : '${session.mode.label} elapsed')
        : (session.pausedByBatteryGuard
            ? 'Paused by Battery Guard'
            : 'Tap to keep screen active');

    return Center(
      child: GestureDetector(
        onTap: onToggle,
        child: SizedBox(
          width: 210,
          height: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 210,
                height: 210,
                child: CircularProgressIndicator(
                  value: isActive ? (session.progress ?? 1.0) : 0.0,
                  strokeWidth: 8,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isActive ? colorScheme.primary : colorScheme.outlineVariant,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 182,
                height: 182,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerLow,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isActive ? Icons.bolt_rounded : Icons.power_settings_new,
                      size: 36,
                      color: isActive
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      primaryLabel,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: isActive
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        secondaryLabel,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: isActive
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
