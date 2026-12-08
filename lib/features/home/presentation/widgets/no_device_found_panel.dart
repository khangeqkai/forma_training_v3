import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';

/// Shown in the pairing dialog when a scan ran to its end and saw no Forma
/// device: what to check, a way to scan again, and a link to the help guide.
class NoDeviceFoundPanel extends StatelessWidget {
  const NoDeviceFoundPanel({
    required this.onScanAgain,
    required this.onOpenHelp,
    super.key,
  });

  final VoidCallback onScanAgain;
  final VoidCallback onOpenHelp;

  static const List<String> _checks = [
    AppStrings.noFormaDeviceCheckPower,
    AppStrings.noFormaDeviceCheckDistance,
    AppStrings.noFormaDeviceCheckOtherPhone,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fontScale = ResponsiveUtils.responsiveFontScale(context);
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            AppStrings.noFormaDeviceTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: GridTypography.size16 * fontScale,
              height: GridTypography.height16,
            ),
          ),
        ),
        SizedBox(height: gap),
        Text(
          AppStrings.noFormaDeviceIntro,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.8),
            fontSize: GridTypography.size14 * fontScale,
            height: GridTypography.height14,
          ),
        ),
        SizedBox(height: gap),
        for (final check in _checks)
          Padding(
            padding: EdgeInsets.only(bottom: gap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, 16),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: Text(
                    check,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontSize: GridTypography.size14 * fontScale,
                      height: GridTypography.height14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: gap),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onScanAgain,
            icon: Icon(
              Icons.search,
              size: ResponsiveUtils.responsiveIconSize(context, 24),
            ),
            label: const Text(AppStrings.scanAgain),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(
                vertical:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ),
            ),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: onOpenHelp,
            child: const Text(AppStrings.connectionHelp),
          ),
        ),
      ],
    );
  }
}
