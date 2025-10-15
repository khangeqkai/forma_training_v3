import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/services/training_adherence_calculator_service.dart';
import '../widgets/rep_force_over_time_chart_widget.dart';

/// Full-screen modal showing detailed rep analytics with force-over-time chart
class IndividualRepDetailModal extends ConsumerWidget {
  final TrainingBreakdownAnalyticsEntity breakdown;
  final TrainingSessionAnalyticsEntity session;

  const IndividualRepDetailModal({
    super.key,
    required this.breakdown,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adherenceCalc = TrainingAdherenceCalculatorService();
    final adherencePct = adherenceCalc.calculateRepAdherence(breakdown);
    final adherenceRating = adherenceCalc.getAdherenceRating(adherencePct);

    // Get target force for this rep from session profile
    final targetForce = _getTargetForceForRep();

    // Calculate force stability (inverse of variance)
    final forceStability = _calculateForceStability();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondary,
            ],
          ),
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
                      'Set ${breakdown.setIndex}, Rep ${breakdown.repIndex}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                    Text(
                      _getHandDisplayText(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                          ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

                    // Force-over-time chart
                    if (breakdown.temporalBlobData != null)
                      _buildForceChart(context),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

                    // Rep Metrics Card
                    _buildRepMetricsCard(context, adherencePct, targetForce),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Contact Quality Card
                    _buildContactQualityCard(context, forceStability, targetForce),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          height: 300,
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
          child: RepForceOverTimeChartWidget(
            breakdown: breakdown,
            session: session,
          ),
        ),
      ),
    );
  }

  Widget _buildRepMetricsCard(BuildContext context, double adherencePct, double? targetForce) {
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
                size: ResponsiveUtils.responsiveIconSize(context, 20),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Text(
                'Rep Metrics',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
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

          // Time in Target
          _buildMetricRow(
            context,
            'Time in Target',
            '${breakdown.timeAboveTargetSeconds.toStringAsFixed(1)}s (${adherencePct.toStringAsFixed(0)}%)',
            null,
            adherencePct >= 85,
          ),

          // Outcome
          Row(
            children: [
              Text(
                'Outcome: ',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                    ),
              ),
              Text(
                breakdown.outcomeIcon,
                style: TextStyle(
                  fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Text(
                breakdown.outcomeText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: breakdown.isSuccess
                          ? Colors.green
                          : breakdown.isFailed
                              ? Colors.red
                              : Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactQualityCard(BuildContext context, double forceStability, double? targetForce) {
    return _buildGlassmorphicCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: ResponsiveUtils.responsiveIconSize(context, 20),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Text(
                'Contact Quality',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Time to Target (placeholder - would need temporal data analysis)
          _buildMetricRow(
            context,
            'Time to Target',
            'Coming soon',
            null,
            true,
          ),

          // Force Stability
          _buildMetricRow(
            context,
            'Force Stability',
            '${forceStability.toStringAsFixed(0)}%',
            '(Low variance = stable hold)',
            forceStability >= 85,
          ),
        ],
      ),
    );
  }

  Widget _buildGlassmorphicCard(BuildContext context, {required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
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
          child: child,
        ),
      ),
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
            flex: 2,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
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
                          size: ResponsiveUtils.responsiveIconSize(context, 16),
                          color: Colors.green,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        value,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.5),
                          fontSize: 11 * ResponsiveUtils.responsiveFontScale(context),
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
    return repSnapshot?.targetLoad;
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

    // Count only work reps (not rest) to find matching rep
    int workRepCount = 0;
    for (final rep in setSnapshot.repetitions) {
      if (rep.type != 'rest') {
        workRepCount++;
        if (workRepCount == breakdown.repIndex) {
          return rep;
        }
      }
    }

    return null;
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
