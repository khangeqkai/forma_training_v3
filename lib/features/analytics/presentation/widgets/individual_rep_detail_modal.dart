import '../analytics_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../widgets/rep_force_over_time_chart_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';

/// Full-screen modal showing detailed rep analytics with force-over-time chart
class IndividualRepDetailModal extends ConsumerWidget {
  static const double _chartHeight = 304;

  final TrainingBreakdownAnalyticsEntity breakdown;
  final TrainingSessionAnalyticsEntity session;

  const IndividualRepDetailModal({
    super.key,
    required this.breakdown,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get target force for this rep from session profile
    final targetForce = _getTargetForceForRep();

    // Calculate force stability (inverse of variance)
    final forceStability = _calculateForceStability();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Main content
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg) + 80, // Space for back button
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      AnalyticsStrings.setAndRep(breakdown.setIndex, breakdown.repIndex),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                    Text(
                      _getHandDisplayText(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x70),
                          ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

                    // Rep Metrics Card (moved above chart)
                    _buildRepMetricsCard(context, targetForce, forceStability),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

                    // Force-over-time chart (moved below metrics)
                    if (breakdown.temporalBlobData != null ||
                        breakdown.temporalBlobUnreadable)
                      _buildForceChart(context),
                  ],
                ),
              ),

              // Back button
              UnifiedBottomBar.backOnly(
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForceChart(BuildContext context) {
    return GlassCard(
borderRadius: AppBorderRadius.lg,
height: _chartHeight,
child: RepForceOverTimeChartWidget(
            breakdown: breakdown,
            session: session,
          ),
);
  }

  Widget _buildRepMetricsCard(BuildContext context, double? targetForce, double forceStability) {
    return _buildGlassmorphicCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.assessment_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Text(
                AnalyticsStrings.repMetrics,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Duration
          _buildMetricRow(
            context,
            'Duration',
            breakdown.formattedDuration,
            targetForce != null ? '(target: ${_getTargetDuration()}s)' : null,
            breakdown.actualDurationSeconds >= _getTargetDurationSeconds(),
          ),

          // Max Force
          _buildMetricRow(
            context,
            'Max Force',
            breakdown.formattedMaxForce,
            null,
            true,
          ),

          // Avg Force
          _buildMetricRow(
            context,
            'Avg Force',
            breakdown.formattedAvgForce,
            targetForce != null ? '(target: ${targetForce.toStringAsFixed(1)}kg)' : null,
            breakdown.actualAvgForce != null &&
                targetForce != null &&
                breakdown.actualAvgForce! >= targetForce * 0.9,
          ),

          // Time Above Target (actually measures time above lower bound = 90% of target)
          _buildMetricRow(
            context,
            'Time Above Target',
            '${breakdown.timeAboveTargetSeconds.toStringAsFixed(1)}s',
            targetForce != null ? '(≥90%: ${(targetForce * 0.9).toStringAsFixed(1)}kg)' : null,
            breakdown.isSuccess,
          ),

          // Force Stability (moved from Contact Quality card)
          _buildMetricRow(
            context,
            'Force Stability',
            '${forceStability.toStringAsFixed(0)}%',
            null,
            forceStability >= 85,
          ),

          // Outcome
          Row(
            children: [
              Text(
                AnalyticsStrings.outcome,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x70),
                    ),
              ),
              Text(
                breakdown.outcomeIcon,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                ),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Text(
                breakdown.outcomeText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: breakdown.isSuccess
                          ? AppColors.metricSustained
                          : breakdown.isFailed
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x70),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlassmorphicCard(BuildContext context, {required Widget child}) {
    return GlassCard(
borderRadius: AppBorderRadius.lg,
padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
child: child,
);
  }

  Widget _buildMetricRow(
    BuildContext context,
    String label,
    String value,
    String? subtitle,
    bool isGood,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x70),
                  ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (isGood && value != 'Coming soon')
                      Padding(
                        padding: EdgeInsets.only(right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                        child: Icon(
                          Icons.check_circle,
                          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                          color: AppColors.metricSustained,
                        ),
                      ),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: AppOpacity.x50),
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getHandDisplayText() {
    // Extract hand info from rep type in profile
    final repSnapshot = _findRepInProfile();
    if (repSnapshot == null) return 'Unknown Hand';

    switch (repSnapshot.type) {
      case 'left':
        return 'Left Hand';
      case 'right':
        return 'Right Hand';
      default:
        return 'Both Hands';
    }
  }

  double? _getTargetForceForRep() {
    final repSnapshot = _findRepInProfile();
    if (repSnapshot == null) return null;

    final targetLoad = repSnapshot.targetLoad;
    if (targetLoad == null) return null;

    // Convert percentage to kg if in percentMaxPull mode
    if (session.trainingProfileSnapshot.targetPowerMode == 'percentMaxPull') {
      final maxValue = repSnapshot.type == 'left'
          ? session.deviceSnapshot?.maxLeftKg
          : session.deviceSnapshot?.maxRightKg;

      if (maxValue != null && maxValue > 0) {
        return (maxValue * targetLoad) / 100.0;
      } else {
        return targetLoad; // Fallback if no max pull data
      }
    } else {
      return targetLoad; // Manual mode - already in kg
    }
  }

  String _getTargetDuration() {
    final repSnapshot = _findRepInProfile();
    if (repSnapshot == null) return '0';
    return repSnapshot.durationSeconds.toString();
  }

  int _getTargetDurationSeconds() {
    final repSnapshot = _findRepInProfile();
    return repSnapshot?.durationSeconds ?? 0;
  }

  RepSnapshot? _findRepInProfile() {
    // Find matching rep in profile snapshot
    // setIndex and repIndex are 1-based in breakdown
    if (breakdown.setIndex > session.trainingProfileSnapshot.sets.length) {
      return null;
    }

    final setSnapshot = session.trainingProfileSnapshot.sets[breakdown.setIndex - 1];

    // repIndex now counts ALL reps (including rest) - directly use as array index
    final repIndexInSet = breakdown.repIndex - 1; // Convert from 1-based to 0-based

    if (repIndexInSet >= setSnapshot.repetitions.length || repIndexInSet < 0) {
      return null;
    }

    return setSnapshot.repetitions[repIndexInSet];
  }

  double _calculateForceStability() {
    // Placeholder - would need temporal data analysis
    // For now, return a reasonable estimate based on variance between max and avg
    if (breakdown.actualMaxForce == null || breakdown.actualAvgForce == null) {
      return 85.0;
    }

    if (breakdown.actualMaxForce == 0) return 85.0;

    final variance = ((breakdown.actualMaxForce! - breakdown.actualAvgForce!) / breakdown.actualMaxForce!) * 100;
    final stability = 100 - variance;

    return stability.clamp(0.0, 100.0);
  }
}
