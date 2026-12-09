import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/training_common_enums.dart';
import '../train_strings.dart';

class PowerPercentageSection extends StatelessWidget {
  /// Width of the big number readout, so +/- buttons do not shift.
  static const double _valueWidth = 120;

  final String title;
  final PowerMode powerMode;
  final int percentage;
  final int manualKg;
  final Function(PowerMode) onPowerModeChanged;
  final Function(int) onPercentageChanged;
  final Function(int) onManualKgChanged;

  const PowerPercentageSection({
    super.key,
    required this.title,
    required this.powerMode,
    required this.percentage,
    required this.manualKg,
    required this.onPowerModeChanged,
    required this.onPercentageChanged,
    required this.onManualKgChanged,
  });

  void _updatePercentage(int delta) {
    final newPercentage = (percentage + delta).clamp(1, 100);
    if (newPercentage != percentage) {
      onPercentageChanged(newPercentage);
    }
  }

  void _updateManualKg(int delta) {
    final newKg = (manualKg + delta).clamp(5, 120);
    if (newKg != manualKg) {
      onManualKgChanged(newKg);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Power Mode Selector
        _buildPowerModeSelector(context),
        
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        
        // Value Adjustment Section
        Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(
                  context, AppBorderRadius.sm),
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          ),
          child: powerMode == PowerMode.manual 
              ? _buildManualKgCounterSection(context)
              : _buildPercentageCounterSection(context),
        ),
      ],
    );
  }

  Widget _buildPowerModeSelector(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x20),
          width: 1,
        ),
      ),
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
      child: Column(
        children: PowerMode.values.map((mode) {
          final isSelected = powerMode == mode;
          return Container(
            margin: EdgeInsets.symmetric(
              vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs / 2),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  onPowerModeChanged(mode);
                },
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x10)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        color: isSelected 
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                      ),
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                      Expanded(
                        child: Text(
                          mode.displayName,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: isSelected 
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPercentageCounterSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TrainStrings.percentage,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w400,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Left button (decrease)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  _updatePercentage(-1);
                },
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.sm),
                ),
                child: Container(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  child: Transform.rotate(
                    angle: -1.5708, // -90 degrees to point left
                    child: Icon(
                      Icons.change_history,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: AppOpacity.x50),
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                  ),
                ),
              ),
            ),
            // Fixed width container for number to handle 100 with responsive scaling
            SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, _valueWidth),
              child: Center(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: percentage.toString(),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      TextSpan(
                        text: '%',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w400,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Right button (increase)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  _updatePercentage(1);
                },
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.sm),
                ),
                child: Container(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  child: Transform.rotate(
                    angle: 1.5708, // 90 degrees to point right
                    child: Icon(
                      Icons.change_history,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: AppOpacity.x50),
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildManualKgCounterSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TrainStrings.weightKg,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w400,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Left button (decrease)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  _updateManualKg(-1);
                },
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.sm),
                ),
                child: Container(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  child: Transform.rotate(
                    angle: -1.5708, // -90 degrees to point left
                    child: Icon(
                      Icons.change_history,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: AppOpacity.x50),
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                  ),
                ),
              ),
            ),
            // Fixed width container for number to handle 120 with responsive scaling
            SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, _valueWidth),
              child: Center(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: manualKg.toString(),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      TextSpan(
                        text: 'kg',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w400,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Right button (increase)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  _updateManualKg(1);
                },
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.sm),
                ),
                child: Container(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  child: Transform.rotate(
                    angle: 1.5708, // 90 degrees to point right
                    child: Icon(
                      Icons.change_history,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: AppOpacity.x50),
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}