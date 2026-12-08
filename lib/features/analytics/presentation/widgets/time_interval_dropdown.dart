import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../domain/enums/chart_time_interval.dart';
import '../controllers/chart_time_interval_controller.dart';
import '../../../../core/theme/typography.dart';

class TimeIntervalDropdown extends ConsumerWidget {
  const TimeIntervalDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedInterval = ref.watch(chartTimeIntervalControllerProvider);
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Time Range:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
              fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
              height: GridTypography.height14,
            ),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          DropdownButton<ChartTimeInterval>(
            value: selectedInterval,
            onChanged: (ChartTimeInterval? newInterval) {
              if (newInterval != null) {
                ref.read(chartTimeIntervalControllerProvider.notifier)
                    .setTimeInterval(newInterval);
              }
            },
            underline: const SizedBox.shrink(),
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: Theme.of(context).colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, 20),
            ),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
              height: GridTypography.height14,
            ),
            dropdownColor: Theme.of(context).colorScheme.surface,
            items: ChartTimeInterval.allIntervals.map((ChartTimeInterval interval) {
              return DropdownMenuItem<ChartTimeInterval>(
                value: interval,
                child: Text(
                  interval.label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                    fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height14,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}