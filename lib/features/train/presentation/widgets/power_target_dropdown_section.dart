import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/training_common_enums.dart';
import '../train_strings.dart';

class PowerTargetDropdownSection extends StatelessWidget {
  final PowerMode powerMode;
  final Function(PowerMode) onPowerModeChanged;

  const PowerTargetDropdownSection({
    super.key,
    required this.powerMode,
    required this.onPowerModeChanged,
  });


  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
        ),
      ),
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                TrainStrings.powerTarget,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Expanded(child: _buildPowerModeDropdown(context)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPowerModeDropdown(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<PowerMode>(
          value: powerMode,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
          ),
          dropdownColor: Theme.of(context).colorScheme.surface,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
          onChanged: (PowerMode? newMode) {
            if (newMode != null) {
              FocusScope.of(context).unfocus();
              onPowerModeChanged(newMode);
            }
          },
          items: PowerMode.values.map<DropdownMenuItem<PowerMode>>((PowerMode mode) {
            return DropdownMenuItem<PowerMode>(
              value: mode,
              child: Text(
                mode.displayName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

}