import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Left arrow (decrease)
          GestureDetector(
            onTap: onDecrease, // Always allow tapping, handle logic in parent
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.keyboard_arrow_left,
                color: colorScheme.primary,
                size: 20,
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
                          : colorScheme.primary.withValues(alpha: 0.6),
                      fontSize: 16,
                      fontWeight: hasValue ? FontWeight.w500 : FontWeight.normal,
                    ),
              ),
            ),
          ),
          // Right arrow (increase)
          GestureDetector(
            onTap: onIncrease, // Always allow tapping, handle logic in parent
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.keyboard_arrow_right,
                color: colorScheme.primary,
                size: 20,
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