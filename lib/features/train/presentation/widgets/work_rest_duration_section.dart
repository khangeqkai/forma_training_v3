import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import 'numeric_input_field.dart';

class WorkRestDurationSection extends StatelessWidget {
  final int workDurationSeconds;
  final int restDurationSeconds;
  final Function(int) onWorkDurationChanged;
  final Function(int) onRestDurationChanged;

  const WorkRestDurationSection({
    super.key,
    required this.workDurationSeconds,
    required this.restDurationSeconds,
    required this.onWorkDurationChanged,
    required this.onRestDurationChanged,
  });


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Interval Timing',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height18,
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.medium),
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          ),
          child: Row(
            children: [
              // Work Duration
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Work',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                            fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height16,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    NumericInputField(
                      value: workDurationSeconds,
                      minValue: 1,
                      maxValue: 300,
                      label: 'seconds',
                      onChanged: onWorkDurationChanged,
                    ),
                  ],
                ),
              ),
              
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
              
              // Rest Duration
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Rest',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                            fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height16,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    NumericInputField(
                      value: restDurationSeconds,
                      minValue: 0,
                      maxValue: 300,
                      label: 'seconds',
                      onChanged: onRestDurationChanged,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}