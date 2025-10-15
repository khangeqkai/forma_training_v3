import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/services/training_adherence_calculator_service.dart';
import '../providers/training_session_analytics_providers.dart';
import 'individual_rep_detail_modal.dart';

/// Training Session Overview Widget
/// Shows completion stats, target comparison, and set-by-set breakdown
class TrainingSessionOverviewWidget extends ConsumerWidget {
  final TrainingSessionAnalyticsEntity session;

  const TrainingSessionOverviewWidget({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakdownAsync = ref.watch(
      trainingBreakdownBySessionProvider(session.id),
    );

    // Calculate safe area for bottom back button
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final backButtonSpace =
        bottomPadding + 8.0 + (isSmallScreen ? 45.0 : 50.0) + 16.0;

    return breakdownAsync.when(
      data: (breakdownRecords) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) +
              backButtonSpace,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Session Completion Card
            _buildCompletionCard(context),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

            // Target vs Actual Performance
            _buildTargetPerformanceCard(context, breakdownRecords),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

            // Set-by-Set Breakdown
            _buildSetBreakdownSection(context, breakdownRecords),

            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

            // Session Notes
            if (session.notes != null && session.notes!.isNotEmpty)
              _buildNotesCard(context),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: ResponsiveUtils.responsiveIconSize(context, 48),
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(
                height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              'Failed to load session data',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionCard(BuildContext context) {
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
              Text(
                'Session Completion',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Completion stats row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    context,
                    icon: session.allRepsCompleted ? '✅' : '⚠️',
                    label: 'Reps',
                    value: '${session.completedRepsCount}/${session.totalRepsCount}',
                    percentage: session.completionPercentage,
                  ),
                  _buildStatItem(
                    context,
                    icon: '📊',
                    label: 'Sets',
                    value: '${session.completedSetsCount}/${session.totalSetsCount}',
                    percentage: (session.completedSetsCount / session.totalSetsCount) * 100,
                  ),
                  _buildStatItem(
                    context,
                    icon: '⏱️',
                    label: 'Duration',
                    value: session.formattedDuration,
                    percentage: null,
                  ),
                ],
              ),

              SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Session rating
              _buildRatingRow(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String icon,
    required String label,
    required String value,
    required double? percentage,
  }) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 24),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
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

  Color _getPercentageColor(BuildContext context, double percentage) {
    if (percentage >= 95) {
      return Colors.green;
    } else if (percentage >= 85) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  Widget _buildRatingRow(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.star,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
          size: 20,
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Text(
          'Rating: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
              ),
        ),
        Text(
          session.sessionRating,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildTargetPerformanceCard(
    BuildContext context,
    List<TrainingBreakdownAnalyticsEntity> breakdownRecords,
  ) {
    // Calculate overall performance
    final workReps = breakdownRecords.where((r) => r.isWorkRep).toList();

    if (workReps.isEmpty) {
      return const SizedBox.shrink();
    }

    // Get target forces from profile (convert percentages to kg if needed)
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
              // Fallback: use raw value if no max pull data
              allTargets.add(targetLoad);
            }
          } else {
            // Manual mode: targetLoad is already in kg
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

    if (allTargets.isEmpty || allActuals.isEmpty) {
      return const SizedBox.shrink();
    }

    final avgTarget = allTargets.reduce((a, b) => a + b) / allTargets.length;
    final avgActual = allActuals.reduce((a, b) => a + b) / allActuals.length;
    final maxActual = allActuals.reduce((a, b) => a > b ? a : b);
    final adherencePercentage = (avgActual / avgTarget) * 100;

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
              Text(
                'Target vs Actual Performance',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildPerformanceMetric(
                    context,
                    label: 'Target Avg',
                    value: '${avgTarget.toStringAsFixed(1)}kg',
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                  ),
                  _buildPerformanceMetric(
                    context,
                    label: 'Actual Avg',
                    value: '${avgActual.toStringAsFixed(1)}kg',
                    color: _getPercentageColor(context, adherencePercentage),
                  ),
                  _buildPerformanceMetric(
                    context,
                    label: 'Actual Max',
                    value: '${maxActual.toStringAsFixed(1)}kg',
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),

              SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Adherence bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
              ),
            ],
          ),
        ),
      ),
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

  Widget _buildSetBreakdownSection(
    BuildContext context,
    List<TrainingBreakdownAnalyticsEntity> breakdownRecords,
  ) {
    // Group records by set
    final setGroups = <int, List<TrainingBreakdownAnalyticsEntity>>{};
    for (var record in breakdownRecords) {
      if (!setGroups.containsKey(record.setIndex)) {
        setGroups[record.setIndex] = [];
      }
      setGroups[record.setIndex]!.add(record);
    }

    // Sort sets by index
    final sortedSetIndices = setGroups.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set-by-Set Breakdown',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

        ...sortedSetIndices.map((setIndex) {
          final setRecords = setGroups[setIndex]!;
          return Padding(
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            child: _buildSetCard(context, setIndex, setRecords),
          );
        }),
      ],
    );
  }

  Widget _buildSetCard(
    BuildContext context,
    int setIndex,
    List<TrainingBreakdownAnalyticsEntity> setRecords,
  ) {
    final workReps = setRecords.where((r) => r.isWorkRep).toList();
    final completedWorkReps = workReps.where((r) => r.isSuccess).length;
    final totalWorkReps = workReps.length;

    // Calculate average force for this set
    final avgForces = workReps
        .where((r) => r.actualAvgForce != null)
        .map((r) => r.actualAvgForce!)
        .toList();
    final setAvgForce =
        avgForces.isNotEmpty ? avgForces.reduce((a, b) => a + b) / avgForces.length : 0.0;

    // Get target for this set (from first work rep, convert if needed)
    // setIndex is 1-based from DB, but profile.sets is 0-based array
    double? targetForce;
    if (setIndex > 0 && setIndex <= session.trainingProfileSnapshot.sets.length) {
      final setSnapshot = session.trainingProfileSnapshot.sets[setIndex - 1];
      final workRepSnapshot = setSnapshot.repetitions.firstWhere(
        (r) => r.type != 'rest',
        orElse: () => setSnapshot.repetitions.first,
      );

      final targetLoad = workRepSnapshot.targetLoad;
      if (targetLoad != null) {
        // Convert percentage to kg if in percentMaxPull mode
        if (session.trainingProfileSnapshot.targetPowerMode == 'percentMaxPull') {
          final maxValue = workRepSnapshot.type == 'left'
              ? session.deviceSnapshot?.maxLeftKg
              : session.deviceSnapshot?.maxRightKg;

          if (maxValue != null && maxValue > 0) {
            targetForce = (maxValue * targetLoad) / 100.0;
          } else {
            targetForce = targetLoad; // Fallback
          }
        } else {
          targetForce = targetLoad; // Manual mode
        }
      }
    }

    final adherence = targetForce != null && targetForce > 0
        ? (setAvgForce / targetForce) * 100
        : null;

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
        ),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
        ),
      ),
      backgroundColor: Colors.transparent,
      collapsedBackgroundColor: Colors.transparent,
      iconColor: Theme.of(context).colorScheme.primary,
      collapsedIconColor: Theme.of(context).colorScheme.primary,
      title: ClipRRect(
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
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            child: Row(
              children: [
                // Set number
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: completedWorkReps == totalWorkReps
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.orange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '$setIndex',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),

                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

                // Set stats
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$completedWorkReps/$totalWorkReps reps',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 8)),
                          Text(
                            completedWorkReps == totalWorkReps ? '✅' : '⚠️',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
                      Text(
                        'Avg: ${setAvgForce.toStringAsFixed(1)}kg',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                            ),
                      ),
                    ],
                  ),
                ),

                // Adherence percentage
                if (adherence != null)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(context, 8),
                      vertical: ResponsiveUtils.responsiveSpacing(context, 4),
                    ),
                    decoration: BoxDecoration(
                      color: _getPercentageColor(context, adherence).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${adherence.toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getPercentageColor(context, adherence),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      children: workReps.map((rep) => _buildRepRow(context, rep)).toList(),
    );
  }

  Widget _buildRepRow(BuildContext context, TrainingBreakdownAnalyticsEntity rep) {
    final adherenceCalc = TrainingAdherenceCalculatorService();
    final adherencePct = adherenceCalc.calculateRepAdherence(rep);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // Open individual rep detail modal
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => IndividualRepDetailModal(
                breakdown: rep,
                session: session,
              ),
            ),
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              // Rep outcome icon
              Text(
                rep.outcomeIcon,
                style: TextStyle(
                  fontSize: 20 * ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

              // Rep info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rep ${rep.repIndex}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '${rep.formattedDuration} • ${rep.formattedAvgForce}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                            fontSize: 11 * ResponsiveUtils.responsiveFontScale(context),
                          ),
                    ),
                  ],
                ),
              ),

              // Adherence for successful reps
              if (rep.isSuccess)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, 8),
                    vertical: ResponsiveUtils.responsiveSpacing(context, 4),
                  ),
                  decoration: BoxDecoration(
                    color: _getPercentageColor(context, adherencePct).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${adherencePct.toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getPercentageColor(context, adherencePct),
                          fontWeight: FontWeight.w600,
                          fontSize: 10 * ResponsiveUtils.responsiveFontScale(context),
                        ),
                  ),
                ),

              // Chevron icon
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                size: ResponsiveUtils.responsiveIconSize(context, 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesCard(BuildContext context) {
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
              Text(
                'Notes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(
                  height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Text(
                session.notes!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
