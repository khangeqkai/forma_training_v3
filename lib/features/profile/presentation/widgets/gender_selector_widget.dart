import 'package:flutter/material.dart';
import '../../domain/entities/user_profile_entity.dart';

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
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      children: [
        _buildGenderOption(
          context,
          gender: const Gender.male(),
          icon: Icons.male,
          label: 'Male',
        ),
        const SizedBox(height: 12),
        _buildGenderOption(
          context,
          gender: const Gender.female(),
          icon: Icons.female,
          label: 'Female',
        ),
        const SizedBox(height: 12),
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
    
    return GestureDetector(
      onTap: () => onGenderChanged(gender),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
              ? colorScheme.primaryContainer 
              : colorScheme.surfaceVariant.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? colorScheme.primary 
                : colorScheme.outline.withValues(alpha: 0.5),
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
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: isSelected 
                    ? colorScheme.onPrimaryContainer 
                    : colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: colorScheme.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}