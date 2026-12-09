import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/snackbar_service.dart';
import '../controllers/profile_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../profile_strings.dart';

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
        borderRadius: AppBorderRadii.md,
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.onErrorContainer,
            size: AppIconSizes.md,
          ),
          AppSizedBox.widthSm,
          Expanded(
            child: Text(
              ProfileStrings.failedToLoadUnitSettings(error),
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
                    SnackBarService.showError(
                      context,
                      'Failed to update unit settings: ${e.toString()}',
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
              ? AppColors.backgroundTop
              : colorScheme.surfaceContainerHighest.withValues(alpha: AppOpacity.x30),
          borderRadius: AppBorderRadii.md,
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: AppOpacity.x50),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: AppEdgeInsets.md,
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary.withValues(alpha: AppOpacity.x10)
                    : colorScheme.surfaceContainerHighest,
                borderRadius: AppBorderRadii.md,
              ),
              child: isLoading
                  ? SizedBox(
                      width: AppIconSizes.md,
                      height: AppIconSizes.md,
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
                      size: AppIconSizes.md,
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
                                  .withValues(alpha: AppOpacity.x80)
                              : colorScheme.onSurfaceVariant
                                  .withValues(alpha: AppOpacity.x80),
                        ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: colorScheme.primary,
                size: AppIconSizes.md,
              ),
          ],
        ),
      ),
    );
  }
}
