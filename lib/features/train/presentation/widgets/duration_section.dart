import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import 'numeric_input_field.dart';

class DurationSection extends StatelessWidget {
  final String title;
  final int minutes;
  final int seconds;
  final Function(int) onMinutesChanged;
  final Function(int) onSecondsChanged;

  const DurationSection({
    super.key,
    required this.title,
    required this.minutes,
    required this.seconds,
    required this.onMinutesChanged,
    required this.onSecondsChanged,
  });


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height18,
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(
                  context, AppBorderRadius.medium),
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          ),
          child: Row(
            children: [
              // Minutes section (left)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    NumericInputField(
                      value: minutes,
                      minValue: 0,
                      maxValue: 59,
                      label: 'minutes',
                      onChanged: (newMinutes) {
                        // Validate total time doesn't exceed 59:59
                        final totalSeconds = (newMinutes * 60) + seconds;
                        if (totalSeconds <= 3599) {
                          onMinutesChanged(newMinutes);
                        }
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
              // Seconds section (right)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    NumericInputField(
                      value: seconds,
                      minValue: 0,
                      maxValue: 59,
                      label: 'seconds',
                      onChanged: (newSeconds) {
                        // Validate total time doesn't exceed 59:59
                        final totalSeconds = (minutes * 60) + newSeconds;
                        if (totalSeconds <= 3599) {
                          onSecondsChanged(newSeconds);
                        }
                      },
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