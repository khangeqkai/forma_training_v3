import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';

class ProfileInfoCard extends ConsumerStatefulWidget {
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
  ConsumerState<ProfileInfoCard> createState() => _ProfileInfoCardState();
}

class _ProfileInfoCardState extends ConsumerState<ProfileInfoCard> {
  @override
  void initState() {
    super.initState();
    // Load climbing metrics after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(climbingMetricsControllerProvider.notifier)
          .getClimbingMetrics(widget.profile.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final climbingMetricsState = ref.watch(climbingMetricsControllerProvider);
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
                  onPressed: widget.onEdit,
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
              widget.profile.name,
              Icons.person,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              context,
              'Age',
              '${widget.profile.age} years old',
              Icons.cake,
            ),
            // Display climbing metrics if available
            if (climbingMetricsState.metrics != null) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                context,
                'Gender',
                climbingMetricsState.metrics!.gender.displayName,
                Icons.wc,
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                context,
                'Weight',
                UnitConverter.formatWeight(
                    climbingMetricsState.metrics!.weightKg,
                    widget.isMetricUnits),
                Icons.monitor_weight,
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                context,
                'Height',
                UnitConverter.formatHeight(
                    climbingMetricsState.metrics!.heightCm,
                    widget.isMetricUnits),
                Icons.height,
              ),
              if (climbingMetricsState.metrics!.hasAnyClimbingGrade) ...[
                const SizedBox(height: 12),
                _buildInfoRow(
                  context,
                  'Climbing Grades',
                  _formatClimbingGrades(climbingMetricsState.metrics!),
                  Icons.terrain,
                ),
              ],
            ] else if (climbingMetricsState.isLoading) ...[
              const SizedBox(height: 12),
              const Center(child: CircularProgressIndicator()),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, String label, String value, IconData icon) {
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

  String _formatClimbingGrades(ClimbingMetricsEntity metrics) {
    final List<String> grades = [];

    if (metrics.hasBoulderingGrade) {
      grades.add('Bouldering: ${metrics.boulderingGradeDisplay}');
    }

    if (metrics.hasSportClimbingGrade) {
      grades.add('Sport: ${metrics.sportClimbingGradeDisplay}');
    }

    if (grades.isEmpty) {
      return "Not set";
    }

    return grades.join('\n');
  }
}
