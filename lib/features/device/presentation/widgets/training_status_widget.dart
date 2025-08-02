import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_session_entity.dart';

class TrainingStatusWidget extends StatelessWidget {
  final TrainingModeState trainingState;

  const TrainingStatusWidget({
    super.key,
    required this.trainingState,
  });

  @override
  Widget build(BuildContext context) {
    final session = trainingState.currentSession!;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timeline,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Training Session',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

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
            const SizedBox(height: 12),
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
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primaryContainer
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      'Current Value',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.currentValue.toStringAsFixed(2),
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          ),
        ),
      ),
    ));
  }

  Widget _buildInfoItem(
      BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: AppEdgeInsets.sm,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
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
