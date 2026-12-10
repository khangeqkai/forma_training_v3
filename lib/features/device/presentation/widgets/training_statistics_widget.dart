import 'package:flutter/material.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';

class TrainingStatisticsWidget extends StatelessWidget {
  final TrainingModeState trainingState;

  const TrainingStatisticsWidget({
    super.key,
    required this.trainingState,
  });

  @override
  Widget build(BuildContext context) {
    final stats = trainingState.currentSession!.statistics;

    return GlassCard(
style: GlassCardStyle.tinted,
borderRadius: AppBorderRadius.lg,
padding: AppEdgeInsets.md,
child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.analytics,
                  color: AppColors.backgroundBottom,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  DeviceStrings.sessionStatistics,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                      context, 'Min', stats.min.toStringAsFixed(2)),
                ),
                Expanded(
                  child: _buildStatItem(
                      context, 'Max', stats.max.toStringAsFixed(2)),
                ),
                Expanded(
                  child: _buildStatItem(
                      context, 'Avg', stats.average.toStringAsFixed(2)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                      context, 'Gestures', stats.gestureEventCount.toString()),
                ),
                Expanded(
                  child: _buildStatItem(
                      context, 'G/Min', stats.gestureRate.toStringAsFixed(1)),
                ),
                Expanded(
                  child: _buildStatItem(
                      context, 'Samples', stats.sampleCount.toString()),
                ),
              ],
            ),
          ],
            ),
);
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
          ),
        ],
      ),
    );
  }
}
