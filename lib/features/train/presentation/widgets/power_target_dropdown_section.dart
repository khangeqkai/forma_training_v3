import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_common_enums.dart';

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
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.medium),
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
                'Power Target',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height18,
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
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<PowerMode>(
          value: powerMode,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
            size: ResponsiveUtils.responsiveIconSize(context, 24),
          ),
          dropdownColor: Theme.of(context).colorScheme.surface,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height14,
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
                      fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height14,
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