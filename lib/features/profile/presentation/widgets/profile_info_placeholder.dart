import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/insight_placeholder.dart';

/// The profile card while the profile loads: a picture and the lines of
/// text beside it, and the Edit profile button, at the card's own sizes.
class ProfileInfoPlaceholder extends StatelessWidget {
  const ProfileInfoPlaceholder({super.key});

  /// Widths of the name, the age line, the grades and the measurements.
  static const double _nameWidth = 160;
  static const double _ageWidth = 96;
  static const double _gradesWidth = 192;
  static const double _measurementsWidth = 128;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassCard(
      padding: AppEdgeInsets.md,
      child: InsightPlaceholder(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const PlaceholderBox(
                  width: AppComponentSizes.profileImage,
                  height: AppComponentSizes.profileImage,
                  radius: AppBorderRadii.full,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PlaceholderText(text.headlineSmall!, width: _nameWidth),
                      const SizedBox(height: AppSpacing.sm),
                      PlaceholderText(text.bodyLarge!, width: _ageWidth),
                      const SizedBox(height: AppSpacing.xs),
                      PlaceholderText(text.titleMedium!, width: _gradesWidth),
                      const SizedBox(height: AppSpacing.xs),
                      PlaceholderText(text.bodyMedium!,
                          width: _measurementsWidth),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const PlaceholderBox(
              height: AppComponentHeights.buttonMedium,
              radius: AppBorderRadii.full,
            ),
          ],
        ),
      ),
    );
  }
}
