import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../domain/entities/user_profile_entity.dart';

class ProfileInfoCard extends ConsumerWidget {
  final UserProfileEntity profile;
  final bool isMetricUnits;
  final VoidCallback onEdit;

  const ProfileInfoCard({
    super.key,
    required this.profile,
    required this.isMetricUnits,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Profile Information',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit,
                    color: theme.colorScheme.primary,
                  ),
                  tooltip: 'Edit Profile',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              context,
              'Name',
              profile.name,
              Icons.person,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              context,
              'Age',
              '${profile.age} years old',
              Icons.cake,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              context,
              'Gender',
              profile.gender.displayName,
              Icons.wc,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              context,
              'Weight',
              UnitConverter.formatWeight(profile.weightKg, isMetricUnits),
              Icons.monitor_weight,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              context,
              'Height',
              UnitConverter.formatHeight(profile.heightCm, isMetricUnits),
              Icons.height,
            ),
            if (profile.climbingType != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                context,
                'Climbing Grade',
                _formatClimbingGrade(profile),
                Icons.terrain,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, IconData icon) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatClimbingGrade(UserProfileEntity profile) {
    if (profile.climbingType == null || 
        profile.climbingScale == null || 
        profile.climbingGrade == null) {
      return "Not set";
    }
    
    final climbingType = profile.climbingType!.displayName;
    final scale = profile.climbingScale!;
    final grade = profile.climbingGrade!;
    
    if (scale == "I don't know" || grade == "I don't know") {
      return "I don't know";
    }
    
    return '$climbingType: $grade ($scale)';
  }
}