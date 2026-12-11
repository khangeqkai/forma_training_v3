import '../analytics_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../domain/entities/session_filter_entity.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../controllers/session_filter_controller.dart';
import '../controllers/paginated_training_sessions_controller.dart';
import '../../domain/services/session_list_merge.dart';
import 'analytics_placeholders.dart';
import 'training_session_list_card.dart';
import '../pages/temporal_data_chart_page.dart';
import 'session_card_widget.dart';
import 'max_pull_trends_header.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import '../../../../core/widgets/insight_placeholder.dart';

class SessionsListWidget extends ConsumerWidget {
  final ScrollController scrollController;

  const SessionsListWidget({
    super.key,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ContentSwap(child: _buildList(context, ref));
  }

  Widget _buildList(BuildContext context, WidgetRef ref) {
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
          const SizedBox(height: AppSpacing.md),
          // Sessions list
          ...state.sessions.map((session) => Column(
            children: [
              SessionCardWidget(
                session: session,
                onTap: () => _navigateToSessionDetail(context, session),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          )),
          
          // Loading indicator for more sessions
          if (state.isLoadingMore) ...[ 
            const SizedBox(height: AppSpacing.md),
            const Center(
              child: CircularProgressIndicator(),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          
          // End of list indicator
          if (!state.hasMoreData && state.sessions.isNotEmpty) ...[ 
            const SizedBox(height: AppSpacing.md),
            Text(
              AnalyticsStrings.youVeReachedTheEndOf,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          
          // Bottom padding for floating navigation bar
          SizedBox(height: BottomBarGeometry.of(context).contentClearance),
        ],
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    return const SessionListPlaceholder();
  }

  Widget _buildError(BuildContext context, String error) {
    return FirstSyncGate(
      error: error,
      child: _buildLoadError(context, error),
    );
  }

  Widget _buildLoadError(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: AppIconSizes.xl,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AnalyticsStrings.errorLoadingSessions,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            error,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return FirstSyncGate(child: _buildNoSessions(context));
  }

  Widget _buildNoSessions(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center_outlined,
            size: AppIconSizes.xxl,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x30),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AnalyticsStrings.noSessionsYet,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AnalyticsStrings.completeAMaxPullSessionTo,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAllSessionsList(BuildContext context, WidgetRef ref) {
    final maxPullState = ref.watch(paginatedSessionsControllerProvider);
    final trainingAsync = ref.watch(paginatedTrainingSessionsControllerProvider);

    if (maxPullState.error != null && maxPullState.sessions.isEmpty) {
      return _buildError(context, maxPullState.error!);
    }
    return trainingAsync.when(
      data: (training) {
        if (maxPullState.isLoading && maxPullState.sessions.isEmpty) {
          return _buildLoading(context);
        }
        final merged = MergedSessionList.of(
          maxPulls: maxPullState.sessions,
          moreMaxPulls: maxPullState.hasMoreData,
          trainings: training.sessions,
          moreTrainings: training.hasMore,
        );
        if (merged.entries.isEmpty && training.unreadableCount == 0) {
          return _buildEmptyState(context);
        }
        return _buildScrollingList(
          context,
          unreadableCount: training.unreadableCount,
          loadMoreError: training.loadMoreError ?? maxPullState.error,
          isLoadingMore:
              training.isLoadingMore || maxPullState.isLoadingMore,
          children: [
            for (final entry in merged.entries)
              switch (entry) {
                MaxPullEntry(:final session) => SessionCardWidget(
                    session: session,
                    onTap: () => _navigateToSessionDetail(context, session),
                      ),
                TrainingEntry(:final session) =>
                  TrainingSessionListCard(session: session),
              },
          ],
        );
      },
      loading: () => _buildLoading(context),
      error: (error, stack) => _buildError(context, '$error'),
    );
  }

  Widget _buildTrainingSessionsList(BuildContext context, WidgetRef ref) {
    return ref.watch(paginatedTrainingSessionsControllerProvider).when(
      data: (training) {
        if (training.sessions.isEmpty && training.unreadableCount == 0) {
          return _buildNoTrainingSessions(context);
        }
        return _buildScrollingList(
          context,
          unreadableCount: training.unreadableCount,
          loadMoreError: training.loadMoreError,
          isLoadingMore: training.isLoadingMore,
          children: [
            for (final session in training.sessions)
              TrainingSessionListCard(session: session),
          ],
        );
      },
      loading: () => _buildLoading(context),
      error: (error, stack) => _buildError(context, '$error'),
    );
  }

  Widget _buildScrollingList(
    BuildContext context, {
    required List<Widget> children,
    required int unreadableCount,
    required String? loadMoreError,
    required bool isLoadingMore,
  }) {
    const spacing = AppSpacing.md;
    final notice = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.error,
        );
    return SingleChildScrollView(
      controller: scrollController,
      child: Column(
        children: [
          if (unreadableCount > 0) ...[
            Text(AnalyticsStrings.unreadableSessions(unreadableCount),
                style: notice, textAlign: TextAlign.center),
            const SizedBox(height: spacing),
          ],
          for (final child in children) ...[child, const SizedBox(height: spacing)],
          if (isLoadingMore) ...[
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: spacing),
          ],
          if (loadMoreError != null) ...[
            Text(AnalyticsStrings.loadMoreFailed(loadMoreError),
                style: notice, textAlign: TextAlign.center),
            const SizedBox(height: spacing),
          ],
          SizedBox(height: BottomBarGeometry.of(context).contentClearance),
        ],
      ),
    );
  }

  Widget _buildNoTrainingSessions(BuildContext context) {
    return FirstSyncGate(child: _buildNoTrainingSessionsYet(context));
  }

  Widget _buildNoTrainingSessionsYet(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center_outlined,
            size: AppIconSizes.xxl,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x30),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AnalyticsStrings.noTrainingSessionsYet,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AnalyticsStrings.completeATrainingSessionToSee,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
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

}