import 'package:flutter/material.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tap_target.dart';

class GenderSelectorWidget extends StatelessWidget {
  final Gender selectedGender;
  final ValueChanged<Gender> onGenderChanged;

  const GenderSelectorWidget({
    super.key,
    required this.selectedGender,
    required this.onGenderChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildGenderOption(
          context,
          gender: const Gender.male(),
          icon: Icons.male,
          label: 'Male',
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildGenderOption(
          context,
          gender: const Gender.female(),
          icon: Icons.female,
          label: 'Female',
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildGenderOption(
          context,
          gender: const Gender.other(),
          icon: Icons.person,
          label: 'Other',
        ),
      ],
    );
  }

  Widget _buildGenderOption(
    BuildContext context, {
    required Gender gender,
    required IconData icon,
    required String label,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = selectedGender == gender;

    return TapTarget(
      onTap: () => onGenderChanged(gender),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.backgroundTop
              : colorScheme.surfaceContainerHighest.withValues(alpha: AppOpacity.x30),
          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: AppOpacity.x50),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
              size: AppIconSizes.md,
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isSelected
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurfaceVariant,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
            ),
            const Spacer(),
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
