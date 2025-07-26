import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/config/app_strings.dart';
import '../controllers/profile_controller.dart';

class UnitToggleWidget extends ConsumerWidget {
  final bool isOnboarding;

  const UnitToggleWidget({
    super.key,
    this.isOnboarding = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);

    // During onboarding, ignore "profile not found" errors as they're expected
    if (profileState.error != null && !isOnboarding) {
      return _buildErrorState(context, profileState.error!);
    }

    if (profileState.isLoading && !isOnboarding) {
      return _buildLoadingState(context);
    }

    return Column(
      children: [
        _buildUnitOption(
          context,
          ref,
          isMetric: true,
          title: AppStrings.metric,
          subtitle: 'Kilograms (kg) & Centimeters (cm)',
          icon: Icons.straighten,
          isSelected: profileState.isMetricUnits,
          isLoading: profileState.isLoading,
        ),
        AppSizedBox.heightMd,
        _buildUnitOption(
          context,
          ref,
          isMetric: false,
          title: AppStrings.imperial,
          subtitle: 'Pounds (lbs) & Feet/Inches (ft/in)',
          icon: Icons.architecture,
          isSelected: !profileState.isMetricUnits,
          isLoading: profileState.isLoading,
        ),
      ],
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppEdgeInsets.lg,
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: AppBorderRadii.large,
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.onErrorContainer,
            size: AppIconSizes.large,
          ),
          AppSizedBox.widthSm,
          Expanded(
            child: Text(
              'Failed to load unit settings: $error',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
            ),
          ),
        ],
      ),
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
    bool isLoading = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: isLoading
          ? null
          : () async {
              if ((isMetric &&
                      !ref.read(profileControllerProvider).isMetricUnits) ||
                  (!isMetric &&
                      ref.read(profileControllerProvider).isMetricUnits)) {
                try {
                  await ref
                      .read(profileControllerProvider.notifier)
                      .toggleUnits();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Failed to update unit settings: ${e.toString()}',
                          style: TextStyle(color: Theme.of(context).colorScheme.onError),
                        ),
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                  }
                }
              }
            },
      child: Container(
        width: double.infinity,
        padding: AppEdgeInsets.lg,
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: AppBorderRadii.extraLarge,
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
              padding: AppEdgeInsets.md,
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary.withValues(alpha: 0.1)
                    : colorScheme.surfaceContainerHighest,
                borderRadius: AppBorderRadii.large,
              ),
              child: isLoading
                  ? SizedBox(
                      width: AppIconSizes.large,
                      height: AppIconSizes.large,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.primary,
                      ),
                    )
                  : Icon(
                      icon,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                      size: AppIconSizes.large,
                    ),
            ),
            AppSizedBox.widthMd,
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
                  AppSizedBox.heightXs,
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isSelected
                              ? colorScheme.onPrimaryContainer
                                  .withValues(alpha: 0.8)
                              : colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.8),
                        ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: colorScheme.primary,
                size: AppIconSizes.large,
              ),
          ],
        ),
      ),
    );
  }
}
