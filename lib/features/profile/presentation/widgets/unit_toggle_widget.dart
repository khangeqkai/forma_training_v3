import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/profile_controller.dart';

class UnitToggleWidget extends ConsumerWidget {
  const UnitToggleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      children: [
        _buildUnitOption(
          context,
          ref,
          isMetric: true,
          title: 'Metric',
          subtitle: 'Kilograms (kg) & Centimeters (cm)',
          icon: Icons.straighten,
          isSelected: profileState.isMetricUnits,
        ),
        const SizedBox(height: 16),
        _buildUnitOption(
          context,
          ref,
          isMetric: false,
          title: 'Imperial',
          subtitle: 'Pounds (lbs) & Feet/Inches (ft/in)',
          icon: Icons.architecture,
          isSelected: !profileState.isMetricUnits,
        ),
      ],
    );
  }

  Widget _buildUnitOption(
    BuildContext context,
    WidgetRef ref, {
    required bool isMetric,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () {
        if ((isMetric && !ref.read(profileControllerProvider).isMetricUnits) ||
            (!isMetric && ref.read(profileControllerProvider).isMetricUnits)) {
          ref.read(profileControllerProvider.notifier).toggleUnits();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected 
              ? colorScheme.primaryContainer 
              : colorScheme.surfaceVariant.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected 
                ? colorScheme.primary 
                : colorScheme.outline.withValues(alpha: 0.5),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected 
                    ? colorScheme.primary.withValues(alpha: 0.1)
                    : colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected 
                    ? colorScheme.primary 
                    : colorScheme.onSurfaceVariant,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isSelected 
                          ? colorScheme.onPrimaryContainer 
                          : colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isSelected 
                          ? colorScheme.onPrimaryContainer.withValues(alpha: 0.8)
                          : colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: colorScheme.primary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}