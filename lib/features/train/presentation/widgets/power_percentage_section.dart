import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_common_enums.dart';

class PowerPercentageSection extends StatelessWidget {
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
                fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height18,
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
                  context, AppBorderRadius.medium),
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
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.medium),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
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
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        color: isSelected 
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                        size: ResponsiveUtils.responsiveIconSize(context, 20),
                      ),
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                      Expanded(
                        child: Text(
                          mode.displayName,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: isSelected 
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                                height: GridTypography.height16,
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
          'Percentage',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height16,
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
                      context, AppBorderRadius.small),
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
                          .withValues(alpha: 0.5),
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
                    ),
                  ),
                ),
              ),
            ),
            // Fixed width container for number to handle 100 with responsive scaling
            SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, 120),
              child: Center(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: percentage.toString(),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize:
                                  GridTypography.size60 * ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.w500,
                              height: 1.0,
                            ),
                      ),
                      TextSpan(
                        text: '%',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize:
                                  GridTypography.size40 * ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.w400,
                              height: 1.0,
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
                      context, AppBorderRadius.small),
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
                          .withValues(alpha: 0.5),
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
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
          'Weight (kg)',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height16,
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
                      context, AppBorderRadius.small),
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
                          .withValues(alpha: 0.5),
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
                    ),
                  ),
                ),
              ),
            ),
            // Fixed width container for number to handle 120 with responsive scaling
            SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, 120),
              child: Center(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: manualKg.toString(),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize:
                                  GridTypography.size60 * ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.w500,
                              height: 1.0,
                            ),
                      ),
                      TextSpan(
                        text: 'kg',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize:
                                  GridTypography.size30 * ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.w400,
                              height: 1.0,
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
                      context, AppBorderRadius.small),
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
                          .withValues(alpha: 0.5),
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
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