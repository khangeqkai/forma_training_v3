import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_common_enums.dart';

class PowerTargetManagementSection extends StatelessWidget {
  final int sets;
  final List<int> powerPercentagePerSet;
  final PowerMode powerMode;
  final Function(List<int>) onPowerPercentagePerSetChanged;

  const PowerTargetManagementSection({
    super.key,
    required this.sets,
    required this.powerPercentagePerSet,
    required this.powerMode,
    required this.onPowerPercentagePerSetChanged,
  });

  void _updatePowerForSet(int setIndex, int delta) {
    // Ensure we have the right number of entries
    List<int> updatedPower = List<int>.from(powerPercentagePerSet);
    
    // Pad or trim the list to match the number of sets
    while (updatedPower.length < sets) {
      // Use the last available power value, or 40 if list is empty
      final defaultPower = updatedPower.isNotEmpty ? updatedPower.last : 40;
      updatedPower.add(defaultPower);
    }
    if (updatedPower.length > sets) {
      updatedPower = updatedPower.take(sets).toList();
    }
    
    // Update the specific set's power percentage
    if (setIndex < updatedPower.length) {
      final newPower = (updatedPower[setIndex] + delta).clamp(powerMode == PowerMode.manual ? 1 : 5, powerMode == PowerMode.manual ? 200 : 100);
      updatedPower[setIndex] = newPower;
      onPowerPercentagePerSetChanged(updatedPower);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ensure we have the right number of power entries
    List<int> currentPower = List<int>.from(powerPercentagePerSet);
    while (currentPower.length < sets) {
      // Use the last available power value, or 40 if list is empty  
      final defaultPower = currentPower.isNotEmpty ? currentPower.last : 40;
      currentPower.add(defaultPower);
    }
    if (currentPower.length > sets) {
      currentPower = currentPower.take(sets).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Power Target Management',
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
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(
                  context, AppBorderRadius.medium),
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          ),
          child: Column(
            children: List.generate(sets, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < sets - 1 
                      ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
                      : 0,
                ),
                child: _buildSetRow(context, index + 1, currentPower[index]),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSetRow(BuildContext context, int setNumber, int powerPercentage) {
    return Row(
      children: [
        // Set label (left)
        Expanded(
          flex: 1,
          child: Text(
            'Set $setNumber',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height16,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
        // Power percentage counter (right)
        Expanded(
          flex: 2,
          child: _buildPowerCounter(context, setNumber - 1, powerPercentage),
        ),
      ],
    );
  }

  Widget _buildPowerCounter(BuildContext context, int setIndex, int powerPercentage) {
    // Display the actual value based on power mode
    String displayValue;
    String unitSuffix;
    
    if (powerMode == PowerMode.manual) {
      // For manual mode, power is direct kg value
      displayValue = powerPercentage.toString();
      unitSuffix = ' kg';
    } else {
      // For percentage modes, show the percentage
      displayValue = powerPercentage.toString();
      unitSuffix = '%';
    }
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Decrease button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              _updatePowerForSet(setIndex, -5);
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
                  size: ResponsiveUtils.responsiveIconSize(context, 18),
                ),
              ),
            ),
          ),
        ),
        // Power value display
        SizedBox(
          width: ResponsiveUtils.responsiveSpacing(context, 80),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  displayValue,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: GridTypography.size32 * ResponsiveUtils.responsiveFontScale(context),
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                ),
                Text(
                  unitSuffix,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                        fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height16,
                        fontWeight: FontWeight.w400,
                      ),
                ),
              ],
            ),
          ),
        ),
        // Increase button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              _updatePowerForSet(setIndex, 5);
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
                  size: ResponsiveUtils.responsiveIconSize(context, 18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}