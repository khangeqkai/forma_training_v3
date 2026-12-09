import '../analytics_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../domain/entities/session_filter_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../controllers/session_filter_controller.dart';
import '../providers/training_sessions_list_provider.dart';
import '../pages/temporal_data_chart_page.dart';
import '../pages/training_session_overview_page.dart';
import '../services/session_display_service.dart';
import 'session_card_widget.dart';
import 'delete_session_dialog.dart';
import 'delete_training_session_dialog.dart';
import 'max_pull_trends_header.dart';

class SessionsListWidget extends ConsumerWidget {
  final ScrollController scrollController;

  const SessionsListWidget({
    super.key,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paginatedState = ref.watch(paginatedSessionsControllerProvider);
    final filter = ref.watch(sessionFilterControllerProvider);

    // Show training sessions only if training filter is selected
    if (filter.sessionType == SessionType.training) {
      return _buildTrainingSessionsList(context, ref);
    }

    // Show max pull sessions only if maxPull filter is selected
    if (filter.sessionType == SessionType.maxPull) {
      if (paginatedState.isLoading && paginatedState.sessions.isEmpty) {
        return _buildLoading(context);
      }

      if (paginatedState.error != null && paginatedState.sessions.isEmpty) {
        return _buildError(context, paginatedState.error!);
      }

      if (paginatedState.sessions.isEmpty) {
        return _buildEmptyState(context);
      }

      return _buildPaginatedSessionsList(context, paginatedState);
    }

    // Show ALL sessions (both max pull and training merged)
    return _buildAllSessionsList(context, ref);
  }

  Widget _buildPaginatedSessionsList(BuildContext context, PaginatedSessionsState state) {
    return SingleChildScrollView(
      controller: scrollController,
      child: Column(
        children: [
          const MaxPullTrendsHeader(),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          // Sessions list
          ...state.sessions.map((session) => Column(
            children: [
              SessionCardWidget(
                session: session,
                onTap: () => _navigateToSessionDetail(context, session),
                onDelete: () => _showDeleteConfirmation(context, session),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            ],
          )),
          
          // Loading indicator for more sessions
          if (state.isLoadingMore) ...[ 
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            const Center(
              child: CircularProgressIndicator(),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          ],
          
          // End of list indicator
          if (!state.hasMoreData && state.sessions.isNotEmpty) ...[ 
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Text(
              AnalyticsStrings.youVeReachedTheEndOf,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          ],
          
          // Bottom padding for floating navigation bar
          SizedBox(height: BottomBarGeometry.of(context).contentClearance),
        ],
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildError(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xl),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            AnalyticsStrings.errorLoadingSessions,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            error,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center_outlined,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xxl),
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x30),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            AnalyticsStrings.noSessionsYet,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            AnalyticsStrings.completeAMaxPullSessionTo,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAllSessionsList(BuildContext context, WidgetRef ref) {
    final maxPullState = ref.watch(paginatedSessionsControllerProvider);
    final trainingSessionsAsync = ref.watch(trainingSessionsListProvider);

    return trainingSessionsAsync.when(
      data: (trainingSessions) {
        // Merge both session types and sort by date
        final allSessions = <dynamic>[];

        // Add max pull sessions with type marker
        for (var session in maxPullState.sessions) {
          allSessions.add({'type': 'maxPull', 'data': session, 'date': session.createdAt});
        }

        // Add training sessions with type marker
        for (var session in trainingSessions) {
          allSessions.add({'type': 'training', 'data': session, 'date': session.completedAt});
        }

        // Sort by date descending (newest first)
        allSessions.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

        if (allSessions.isEmpty) {
          return _buildEmptyState(context);
        }

        return SingleChildScrollView(
          controller: scrollController,
          child: Column(
            children: [
              ...allSessions.map((sessionWrapper) {
                if (sessionWrapper['type'] == 'maxPull') {
                  final session = sessionWrapper['data'] as MaxPullSessionEntity;
                  return Column(
                    children: [
                      SessionCardWidget(
                        session: session,
                        onTap: () => _navigateToSessionDetail(context, session),
                        onDelete: () => _showDeleteConfirmation(context, session),
                      ),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    ],
                  );
                } else {
                  final session = sessionWrapper['data'] as TrainingSessionListItem;
                  return Column(
                    children: [
                      _buildTrainingSessionCard(context, session),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    ],
                  );
                }
              }),
              SizedBox(height: BottomBarGeometry.of(context).contentClearance),
            ],
          ),
        );
      },
      loading: () => _buildLoading(context),
      error: (error, stack) => _buildError(context, error.toString()),
    );
  }

  Widget _buildTrainingSessionsList(BuildContext context, WidgetRef ref) {
    final trainingSessions = ref.watch(trainingSessionsListProvider);

    return trainingSessions.when(
      data: (sessions) {
        if (sessions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.fitness_center_outlined,
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xxl),
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x30),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                Text(
                  AnalyticsStrings.noTrainingSessionsYet,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Text(
                  AnalyticsStrings.completeATrainingSessionToSee,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          controller: scrollController,
          child: Column(
            children: [
              ...sessions.map((session) => Column(
                children: [
                  _buildTrainingSessionCard(context, session),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                ],
              )),
              SizedBox(height: BottomBarGeometry.of(context).contentClearance),
            ],
          ),
        );
      },
      loading: () => _buildLoading(context),
      error: (error, stack) => _buildError(context, error.toString()),
    );
  }

  Widget _buildTrainingSessionCard(BuildContext context, TrainingSessionListItem session) {
    final sessionDisplayService = SessionDisplayService();

    return SizedBox(
      height: ResponsiveUtils.isSmallMobile(context)
          ? AppComponentHeights.trainingCardSmall
          : AppComponentHeights.trainingCardStandard,
      width: double.infinity,
      child: GlassCard(
borderRadius: AppBorderRadius.lg,
padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.lg
                        : AppSpacing.xl,
                    vertical: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.md
                        : AppSpacing.lg,
                  ),
onTap: () {
                  // Navigate to training session overview
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => TrainingSessionOverviewPage(
                        sessionId: session.id,
                      ),
                    ),
                  );
                },
child: Row(
                    children: [
                      // Session details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                      // Session title (adaptive font size for long names)
                      Text(
                        '${session.profileName} - ${sessionDisplayService.formatDate(session.completedAt)}',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 2),

                      // Reps and duration
                      Text(
                        '${session.completedReps}/${session.totalReps} reps • ${(session.actualDurationSeconds ~/ 60)}:${(session.actualDurationSeconds % 60).toInt().toString().padLeft(2, '0')}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),

                      const SizedBox(height: 2),

                      // Device info with color dot
                      if (session.deviceName != null)
                        Row(
                          children: [
                            // Device color dot
                            if (session.deviceColorHex != null) ...[
                              Container(
                                width: ResponsiveUtils.isSmallMobile(context) ? AppSpacing.xs : AppSpacing.sm,
                                height: ResponsiveUtils.isSmallMobile(context) ? AppSpacing.xs : AppSpacing.sm,
                                decoration: BoxDecoration(
                                  color: sessionDisplayService.parseDeviceColor(
                                    session.deviceColorHex!,
                                    Theme.of(context).colorScheme.primary
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x20),
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                            ],
                            // Device name and size
                            Expanded(
                              child: Text(
                                '${session.deviceName}${session.deviceSize != null ? " • ${session.deviceSize}mm" : ""}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                                    ),
                              ),
                            ),
                          ],
                        ),

                      // Session rating (difficulty)
                      if (session.sessionRating.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          sessionDisplayService.getSessionRatingDisplayName(session.sessionRating),
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x80),
                              ),
                        ),
                      ],

                      // Session notes (below difficulty)
                      if (session.notes?.isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Text(
                          session.notes!,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                          ],
                        ),
                      ),

                      // Delete button
                      GestureDetector(
                        onTap: () => _showDeleteTrainingSessionConfirmation(context, session),
                        child: Container(
                          width: ResponsiveUtils.responsiveIconSize(context, AppComponentHeights.buttonSmall),
                          height: ResponsiveUtils.responsiveIconSize(context, AppComponentHeights.buttonSmall),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error.withValues(alpha: AppOpacity.x10),
                            borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 8)),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.error.withValues(alpha: AppOpacity.x30),
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                          ),
                        ),
                      ),
                    ],
                  ),
),
    );
  }

  void _navigateToSessionDetail(BuildContext context, MaxPullSessionEntity session) {
    // Always navigate to the session detail page
    // The page will handle whether to show chart tab or not based on temporal data availability
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TemporalDataChartPage(sessionId: session.id),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, MaxPullSessionEntity session) {
    showDialog(
      context: context,
      builder: (BuildContext context) => DeleteSessionDialog(session: session),
    );
  }

  void _showDeleteTrainingSessionConfirmation(BuildContext context, TrainingSessionListItem session) {
    // Create a minimal entity for the dialog - it only needs id, profile name, completed date, and duration
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) => DeleteTrainingSessionDialog(
        session: TrainingSessionAnalyticsEntity(
          id: session.id,
          userId: '', // Not needed for delete
          trainingProfileSnapshot: TrainingProfileSnapshot(
            name: session.profileName,
            deviceId: '',
            targetPowerMode: '',
            sets: [],
          ),
          sessionRating: session.sessionRating,
          deviceSnapshot: null,
          notes: session.notes,
          climbingMetricsSnapshot: null,
          completionMap: [],
          actualDurationSeconds: session.actualDurationSeconds,
          allRepsCompleted: session.allRepsCompleted,
          startedAt: session.completedAt,
          completedAt: session.completedAt,
          createdAt: session.completedAt,
        ),
      ),
    );
  }
}