import 'package:flutter/material.dart';

import 'package:screen_activa/design_system/atoms/color/app_color_roles.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_radius.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_size.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_spacing.dart';
import 'package:screen_activa/design_system/atoms/motion/app_motion.dart';

/// Row of [segmentCount] bars with the first [litSegments] filled.
class SegmentedProgressBar extends StatelessWidget {
  const SegmentedProgressBar({
    super.key,
    required this.segmentCount,
    required this.litSegments,
  });

  final int segmentCount;
  final int litSegments;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: List.generate(segmentCount, (index) {
        return Expanded(
          child: AnimatedContainer(
            duration: AppMotion.fast,
            height: AppSize.progressSegment,
            margin: EdgeInsets.only(
              right: index == segmentCount - 1 ? 0 : AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.xs,
              color: index < litSegments
                  ? colorScheme.primary
                  : colorScheme.progressTrack,
            ),
          ),
        );
      }),
    );
  }
}
