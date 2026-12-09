import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/component_heights.dart';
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
import '../../../../core/theme/bottom_bar_geometry.dart';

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
              'You\'ve reached the end of your sessions',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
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
            size: ResponsiveUtils.responsiveIconSize(context, 48),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            'Error loading sessions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            error,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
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
            size: ResponsiveUtils.responsiveIconSize(context, 64),
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            'No Sessions Yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            'Complete a max pull session to see your analytics',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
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
                  size: ResponsiveUtils.responsiveIconSize(context, 64),
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                Text(
                  'No Training Sessions Yet',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Text(
                  'Complete a training session to see your analytics',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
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
                borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.lg
                        : AppSpacing.xl,
                    vertical: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.md
                        : AppSpacing.lg,
                  ),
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
                            .headlineSmall
                            ?.copyWith(
                              fontSize: _getAdaptiveTitleFontSize(
                                context,
                                session.profileName,
                              ),
                              color: Theme.of(context).colorScheme.primary,
                              height: 1.0,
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
                            .bodyMedium
                            ?.copyWith(
                              fontSize:
                                  (ResponsiveUtils.isSmallMobile(context)
                                          ? 11
                                          : 12) *
                                      ResponsiveUtils.responsiveFontScale(
                                          context),
                              color: Theme.of(context).colorScheme.primary,
                              height: 1.2,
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
                                width: ResponsiveUtils.isSmallMobile(context) ? 6 : 8,
                                height: ResponsiveUtils.isSmallMobile(context) ? 6 : 8,
                                decoration: BoxDecoration(
                                  color: sessionDisplayService.parseDeviceColor(
                                    session.deviceColorHex!,
                                    Theme.of(context).colorScheme.primary
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                                    width: 0.5,
                                  ),
                                ),
                              ),
                              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
                            ],
                            // Device name and size
                            Expanded(
                              child: Text(
                                '${session.deviceName}${session.deviceSize != null ? " • ${session.deviceSize}mm" : ""}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontSize:
                                          (ResponsiveUtils.isSmallMobile(context)
                                                  ? 10
                                                  : 11) *
                                              ResponsiveUtils.responsiveFontScale(
                                                  context),
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                      height: 1.2,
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
                              .bodySmall
                              ?.copyWith(
                                fontSize:
                                    (ResponsiveUtils.isSmallMobile(context)
                                            ? 10
                                            : 11) *
                                        ResponsiveUtils.responsiveFontScale(
                                            context),
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                                height: 1.2,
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
                              .bodySmall
                              ?.copyWith(
                                fontSize:
                                    (ResponsiveUtils.isSmallMobile(context)
                                            ? 10
                                            : 11) *
                                        ResponsiveUtils.responsiveFontScale(
                                            context),
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                height: 1.2,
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
                          width: ResponsiveUtils.responsiveIconSize(context, 40),
                          height: ResponsiveUtils.responsiveIconSize(context, 40),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 8)),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                            size: ResponsiveUtils.responsiveIconSize(context, 24),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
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

  /// Calculate adaptive font size for training session title based on profile name length
  /// Long names get smaller font to prevent wrapping and bottom overflow
  double _getAdaptiveTitleFontSize(BuildContext context, String profileName) {
    // Title format: "{profileName} - {date}"
    // Date adds ~13 characters (e.g., "Nov 11, 2025")
    // With separator " - ", total overhead is ~16 characters

    final totalLength = profileName.length + 16;

    // Thresholds based on average character width and card width
    // - Short names (< 25 total chars): Normal size (18/16)
    // - Medium names (25-35 chars): Reduced size (15/14)
    // - Long names (> 35 chars): Small size (13/12)

    final double baseFontSize;
    if (totalLength > 35) {
      // Long name - use small font
      baseFontSize = ResponsiveUtils.isSmallMobile(context) ? 12 : 13;
    } else if (totalLength > 25) {
      // Medium name - use medium font
      baseFontSize = ResponsiveUtils.isSmallMobile(context) ? 14 : 15;
    } else {
      // Short name - use normal font
      baseFontSize = ResponsiveUtils.isSmallMobile(context) ? 16 : 18;
    }

    return baseFontSize * ResponsiveUtils.responsiveFontScale(context);
  }
}