import 'package:flutter/material.dart';

import 'package:screen_activa/design_system/atoms/color/app_color_roles.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_size.dart';
import 'package:screen_activa/design_system/atoms/motion/app_motion.dart';

/// Small dot that glows while [isActive].
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: AppMotion.normal,
      width: AppSize.statusDot,
      height: AppSize.statusDot,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? colorScheme.primary : colorScheme.dotIdle,
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: colorScheme.dotGlow,
                  blurRadius: AppSize.statusDotGlow,
                ),
              ]
            : null,
      ),
    );
  }
}
