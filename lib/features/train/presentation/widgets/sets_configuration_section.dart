import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/endurance_profile_entity.dart';

class SetsConfigurationSection extends StatelessWidget {
  final List<SetConfig> setsConfig;
  final PowerMode powerMode;
  final Function(List<SetConfig>) onSetsConfigChanged;

  const SetsConfigurationSection({
    super.key,
    required this.setsConfig,
    required this.powerMode,
    required this.onSetsConfigChanged,
  });

  void _updateSetConfig(int setIndex, {int? newReps, int? newPower}) {
    List<SetConfig> updatedConfig = List<SetConfig>.from(setsConfig);
    
    if (setIndex < updatedConfig.length) {
      final currentConfig = updatedConfig[setIndex];
      updatedConfig[setIndex] = SetConfig(
        reps: newReps ?? currentConfig.reps,
        power: newPower ?? currentConfig.power,
      );
      onSetsConfigChanged(updatedConfig);
    }
  }

  void _addSet() {
    final lastConfig = setsConfig.isNotEmpty ? setsConfig.last : const SetConfig(reps: 12, power: 40);
    final newConfig = List<SetConfig>.from(setsConfig)..add(lastConfig);
    onSetsConfigChanged(newConfig);
  }

  void _removeSet() {
    if (setsConfig.length > 1) {
      final newConfig = List<SetConfig>.from(setsConfig)..removeLast();
      onSetsConfigChanged(newConfig);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with sets control
        Row(
          children: [
            Text(
              'Set Management',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 18 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            // Sets counter and controls
            Row(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _removeSet,
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                    child: Container(
                      padding: EdgeInsets.all(
                        ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                      ),
                      child: Icon(
                        Icons.remove,
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                        size: ResponsiveUtils.responsiveIconSize(context, 20),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                  child: Text(
                    '${setsConfig.length} Sets',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Poppins',
                        ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _addSet,
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                    child: Container(
                      padding: EdgeInsets.all(
                        ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                      ),
                      child: Icon(
                        Icons.add,
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                        size: ResponsiveUtils.responsiveIconSize(context, 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Sets configuration list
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
          child: Column(
            children: [
              // Table headers (only once at the top)
              if (setsConfig.isNotEmpty) _buildTableHeader(context),
              
              // Sets rows
              ...List.generate(setsConfig.length, (index) {
                return Padding(
                  padding: EdgeInsets.only(
                    top: index == 0 
                        ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)
                        : 0,
                    bottom: index < setsConfig.length - 1 
                        ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
                        : 0,
                  ),
                  child: _buildSetRow(context, index + 1, setsConfig[index]),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    return Row(
      children: [
        // Set header - 1/3 width
        Expanded(
          flex: 1,
          child: Center(
            child: Text(
              'Set',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    fontSize: 13 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
        
        // Reps header - 1/3 width
        Expanded(
          flex: 1,
          child: Center(
            child: Text(
              'Reps',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    fontSize: 13 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
        
        // Power header - 1/3 width
        Expanded(
          flex: 1,
          child: Center(
            child: Text(
              powerMode == PowerMode.manual ? 'Power (kg)' : 'Power (%)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    fontSize: 13 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSetRow(BuildContext context, int setNumber, SetConfig config) {
    return SizedBox(
      height: 50, // Fixed height to prevent wrapping
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Set column - 1/3 width
          Expanded(
            flex: 1,
            child: Center(
              child: Text(
                '$setNumber',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 18 * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
              ),
            ),
          ),
          
          // Reps column - 1/3 width
          Expanded(
            flex: 1,
            child: Center(
              child: _buildCompactCounter(
                context,
                config.reps.toString(),
                () => _updateSetConfig(setNumber - 1, newReps: (config.reps - 1).clamp(1, 99)),
                () => _updateSetConfig(setNumber - 1, newReps: (config.reps + 1).clamp(1, 99)),
              ),
            ),
          ),
          
          // Power column - 1/3 width
          Expanded(
            flex: 1,
            child: Center(
              child: _buildCompactCounter(
                context,
                powerMode == PowerMode.manual 
                    ? config.power.toString()  // Direct kg value
                    : config.power.toString(), // Percentage value
                () => _updateSetConfig(setNumber - 1, newPower: (config.power - (powerMode == PowerMode.manual ? 1 : 5)).clamp(powerMode == PowerMode.manual ? 1 : 5, powerMode == PowerMode.manual ? 200 : 100)),
                () => _updateSetConfig(setNumber - 1, newPower: (config.power + (powerMode == PowerMode.manual ? 1 : 5)).clamp(powerMode == PowerMode.manual ? 1 : 5, powerMode == PowerMode.manual ? 200 : 100)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCounter(BuildContext context, String value, VoidCallback onDecrease, VoidCallback onIncrease) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Decrease button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              onDecrease();
            },
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              child: Transform.rotate(
                angle: -1.5708, // -90 degrees to point left
                child: Icon(
                  Icons.change_history,
                  color: Theme.of(context).colorScheme.primary,
                  size: 18,
                ),
              ),
            ),
          ),
        ),
        
        // Value display
        Container(
          width: 32,
          alignment: Alignment.center,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 18 * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
          ),
        ),
        
        // Increase button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              onIncrease();
            },
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              child: Transform.rotate(
                angle: 1.5708, // 90 degrees to point right
                child: Icon(
                  Icons.change_history,
                  color: Theme.of(context).colorScheme.primary,
                  size: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

}