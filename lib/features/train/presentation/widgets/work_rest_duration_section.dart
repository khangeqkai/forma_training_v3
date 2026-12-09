import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'numeric_input_field.dart';
import '../train_strings.dart';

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
          TrainStrings.intervalTiming,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: AppOpacity.x10),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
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
                      TrainStrings.work,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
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
                      TrainStrings.rest,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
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