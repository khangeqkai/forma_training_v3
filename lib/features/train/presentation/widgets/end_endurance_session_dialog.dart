import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/responsive_helpers.dart';

class EndEnduranceSessionDialog extends StatelessWidget {
  const EndEnduranceSessionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.stop_circle_outlined,
            color: Theme.of(context).colorScheme.primary,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              'End Session',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! *
                    ResponsiveUtils.responsiveFontScale(context),
              ),
            ),
          ),
        ],
      ),
      content: Text(
        'Are you sure you want to end your endurance session?',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
              ResponsiveUtils.responsiveFontScale(context),
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false), // Return false for "No"
          child: Text(
            'No',
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                  ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true), // Return true for "Yes"
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
              ),
            ),
          ),
          child: Text(
            'Yes',
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! *
                  ResponsiveUtils.responsiveFontScale(context),
            ),
          ),
        ),
      ],
    );
  }
}