import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/training_session_entity.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';

class TrainingStatusWidget extends StatelessWidget {
  final TrainingModeState trainingState;

  const TrainingStatusWidget({
    super.key,
    required this.trainingState,
  });

  @override
  Widget build(BuildContext context) {
    final session = trainingState.currentSession!;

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
                  Icons.timeline,
                  color: AppColors.backgroundBottom,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  DeviceStrings.trainingSession,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Session Info
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Duration',
                    _formatDuration(session.duration),
                    Icons.timer,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Status',
                    session.status.name.toUpperCase(),
                    Icons.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Samples',
                    session.totalSamples.toString(),
                    Icons.data_usage,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    context,
                    'Data Rate',
                    '${session.dataRate.toStringAsFixed(1)} Hz',
                    Icons.speed,
                  ),
                ),
              ],
            ),

            // Current Value (if active)
            if (trainingState.isTrainingActive) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                decoration: BoxDecoration(
                  color: AppColors.backgroundTop
                      .withValues(alpha: AppOpacity.x30),
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                ),
                child: Column(
                  children: [
                    Text(
                      DeviceStrings.currentValue,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      session.currentValue.toStringAsFixed(2),
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'monospace',
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          ),
);
  }

  Widget _buildInfoItem(
      BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: AppEdgeInsets.sm,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: AppIconSizes.sm,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }
}
