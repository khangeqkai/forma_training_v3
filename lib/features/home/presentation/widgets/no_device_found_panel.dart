import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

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
    const gap = AppSpacing.sm;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            AppStrings.noFormaDeviceTitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: AppFontWeight.emphasis,
            ),
          ),
        ),
        const SizedBox(height: gap),
        Text(
          AppStrings.noFormaDeviceIntro,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: gap),
        for (final check in _checks)
          Padding(
            padding: const EdgeInsets.only(bottom: gap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: colorScheme.primary,
                  size: AppIconSizes.sm,
                ),
                const SizedBox(width: gap),
                Expanded(
                  child: Text(
                    check,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: gap),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onScanAgain,
            icon: const Icon(
              Icons.search,
              size: AppIconSizes.md,
            ),
            label: const Text(AppStrings.scanAgain),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(
                vertical:
                    AppSpacing.md,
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
