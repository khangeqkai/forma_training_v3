import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tap_target.dart';

class WeightArrowField extends ConsumerWidget {
  final String hint;
  final double? weight;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const WeightArrowField({
    super.key,
    required this.hint,
    this.weight,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    final unitLabel = isMetric ? 'kg' : 'lbs';
    final colorScheme = Theme.of(context).colorScheme;
    final hasValue = weight != null;

    return FormFieldSurface(
      child: Row(
        children: [
          // Left arrow (decrease)
          TapTarget(
            onTap: onDecrease, // Always allow tapping, handle logic in parent
            child: Container(
              width: AppIconSizes.lg,
              height: AppIconSizes.lg,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Icon(
                Icons.keyboard_arrow_left,
                color: colorScheme.primary,
                size: AppIconSizes.md,
              ),
            ),
          ),
          // Weight display with label
          Expanded(
            child: Center(
              child: Text(
                hasValue 
                  ? '$hint: ${_getDisplayWeight(weight!, isMetric).round()} $unitLabel'
                  : hint,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: hasValue
                          ? colorScheme.primary
                          : colorScheme.primary.withValues(alpha: AppOpacity.x60),
                      fontWeight: hasValue ? FontWeight.w500 : FontWeight.w400,
                    ),
              ),
            ),
          ),
          // Right arrow (increase)
          TapTarget(
            onTap: onIncrease, // Always allow tapping, handle logic in parent
            child: Container(
              width: AppIconSizes.lg,
              height: AppIconSizes.lg,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Icon(
                Icons.keyboard_arrow_right,
                color: colorScheme.primary,
                size: AppIconSizes.md,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  double _getDisplayWeight(double weightInKg, bool isMetric) {
    return isMetric ? weightInKg : UnitConversionService.kgToLbs(weightInKg);
  }
}