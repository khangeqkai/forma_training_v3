import '../analytics_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/enums/chart_time_interval.dart';
import '../controllers/chart_time_interval_controller.dart';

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
        color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.xl),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AnalyticsStrings.timeRange,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w500,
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
              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
            ),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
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