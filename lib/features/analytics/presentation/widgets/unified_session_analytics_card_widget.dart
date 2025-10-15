import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_insights_entity.dart';

/// Unified Session Analytics Card
/// Combines session completion, target performance, and performance insights
class UnifiedSessionAnalyticsCardWidget extends ConsumerWidget {
  final TrainingSessionAnalyticsEntity session;
  final List<TrainingBreakdownAnalyticsEntity> breakdownRecords;
  final TrainingInsightsEntity? insights;

  const UnifiedSessionAnalyticsCardWidget({
    super.key,
    required this.session,
    required this.breakdownRecords,
    this.insights,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Calculate target vs actual metrics
    final workReps = breakdownRecords.where((r) => r.isWorkRep).toList();

    if (workReps.isEmpty) {
      return const SizedBox.shrink();
    }

    // Calculate target and actual forces
    final profile = session.trainingProfileSnapshot;
    final allTargets = <double>[];
    final allActuals = <double>[];

    for (var setSnapshot in profile.sets) {
      for (var repSnapshot in setSnapshot.repetitions) {
        if (repSnapshot.targetLoad != null) {
          final targetLoad = repSnapshot.targetLoad!;

          // Convert percentage to kg if in percentMaxPull mode
          if (profile.targetPowerMode == 'percentMaxPull') {
            final maxValue = repSnapshot.type == 'left'
                ? session.deviceSnapshot?.maxLeftKg
                : session.deviceSnapshot?.maxRightKg;

            if (maxValue != null && maxValue > 0) {
              allTargets.add((maxValue * targetLoad) / 100.0);
            } else {
              allTargets.add(targetLoad);
            }
          } else {
            allTargets.add(targetLoad);
          }
        }
      }
    }

    for (var workRep in workReps) {
      if (workRep.actualAvgForce != null) {
        allActuals.add(workRep.actualAvgForce!);
      }
    }

    final double? avgTarget = allTargets.isNotEmpty
        ? allTargets.reduce((a, b) => a + b) / allTargets.length
        : null;
    final double? avgActual = allActuals.isNotEmpty
        ? allActuals.reduce((a, b) => a + b) / allActuals.length
        : null;
    final double? maxActual = allActuals.isNotEmpty
        ? allActuals.reduce((a, b) => a > b ? a : b)
        : null;
    final double? adherencePercentage =
        (avgTarget != null && avgActual != null && avgTarget > 0)
            ? (avgActual / avgTarget) * 100
            : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
            ),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Session Summary',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

              // Session Completion Stats
              _buildSectionTitle(context, 'Completion'),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    context,
                    label: 'Reps',
                    value: '${session.completedRepsCount}/${session.totalRepsCount}',
                    percentage: session.completionPercentage,
                  ),
                  _buildStatItem(
                    context,
                    label: 'Sets',
                    value: '${session.completedSetsCount}/${session.totalSetsCount}',
                    percentage: (session.completedSetsCount / session.totalSetsCount) * 100,
                  ),
                  _buildStatItem(
                    context,
                    label: 'Duration',
                    value: session.formattedDuration,
                    percentage: null,
                  ),
                ],
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

              // Session Rating
              Row(
                children: [
                  Icon(
                    Icons.star,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    size: 16,
                  ),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                  Text(
                    'Rating: ',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                        ),
                  ),
                  Text(
                    session.sessionRating,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),

              // Divider
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                ),
                child: Divider(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                  height: 1,
                ),
              ),

              // Performance Metrics
              _buildSectionTitle(context, 'Performance'),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  if (avgTarget != null)
                    _buildPerformanceMetric(
                      context,
                      label: 'Target Avg',
                      value: '${avgTarget.toStringAsFixed(1)}kg',
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    ),
                  if (avgActual != null)
                    _buildPerformanceMetric(
                      context,
                      label: 'Actual Avg',
                      value: '${avgActual.toStringAsFixed(1)}kg',
                      color: adherencePercentage != null
                          ? _getPercentageColor(context, adherencePercentage)
                          : Theme.of(context).colorScheme.primary,
                    ),
                  if (maxActual != null)
                    _buildPerformanceMetric(
                      context,
                      label: 'Actual Max',
                      value: '${maxActual.toStringAsFixed(1)}kg',
                      color: Theme.of(context).colorScheme.primary,
                    ),
                ],
              ),

              // Adherence Bar
              if (adherencePercentage != null) ...[
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Target Adherence',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                          ),
                    ),
                    Text(
                      '${adherencePercentage.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getPercentageColor(context, adherencePercentage),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (adherencePercentage / 100).clamp(0.0, 1.0),
                    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getPercentageColor(context, adherencePercentage),
                    ),
                    minHeight: 8,
                  ),
                ),
              ],

              // Performance Insights
              if (insights != null) ...[
                // Divider
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                  child: Divider(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                    height: 1,
                  ),
                ),

                _buildSectionTitle(context, 'Rep Highlights'),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

                // Best Rep
                if (insights!.bestRep != null) ...[
                  _buildInsightRow(
                    context,
                    icon: Icons.star_outline,
                    title: 'Best Rep',
                    value: insights!.bestRepDisplayText ?? '',
                    subtitle: '${insights!.bestRep!.formattedDuration} • ${insights!.bestRep!.formattedAvgForce}',
                  ),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                ],

                // Challenging Rep
                if (insights!.mostChallengingRep != null)
                  _buildInsightRow(
                    context,
                    icon: Icons.flag_outlined,
                    title: 'Challenging Rep',
                    value: insights!.challengingRepDisplayText ?? '',
                    subtitle: '${insights!.mostChallengingRep!.formattedDuration} • ${insights!.mostChallengingRep!.formattedAvgForce}',
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
            fontWeight: FontWeight.w600,
            fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
            letterSpacing: 0.5,
          ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String label,
    required String value,
    required double? percentage,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
        if (percentage != null) ...[
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
          Text(
            '${percentage.toStringAsFixed(0)}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _getPercentageColor(context, percentage),
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }

  Widget _buildPerformanceMetric(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildInsightRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
          size: ResponsiveUtils.responsiveIconSize(context, 18),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                      fontSize: 11 * ResponsiveUtils.responsiveFontScale(context),
                    ),
              ),
              const SizedBox(height: 2),

              // Value
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 2),

              // Subtitle
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                      fontSize: 11 * ResponsiveUtils.responsiveFontScale(context),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getPercentageColor(BuildContext context, double percentage) {
    if (percentage >= 95) {
      return Colors.green;
    } else if (percentage >= 85) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
}
