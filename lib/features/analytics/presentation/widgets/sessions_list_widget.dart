import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../pages/temporal_data_chart_page.dart';
import 'session_card_widget.dart';
import 'delete_session_dialog.dart';

class SessionsListWidget extends ConsumerWidget {
  final ScrollController scrollController;

  const SessionsListWidget({
    super.key,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paginatedState = ref.watch(paginatedSessionsControllerProvider);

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

  Widget _buildPaginatedSessionsList(BuildContext context, PaginatedSessionsState state) {
    return SingleChildScrollView(
      controller: scrollController,
      child: Column(
        children: [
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
          
          // Bottom padding for navigation bar
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 100)),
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

  void _navigateToSessionDetail(BuildContext context, MaxPullSessionEntity session) {
    // If session has temporal data, show the chart
    if (session.temporalDataBlob != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => TemporalDataChartPage(sessionId: session.id),
        ),
      );
    } else {
      // Show session details without chart
      SnackBarService.showInfo(
        context,
        'No chart data available for this session',
      );
    }
  }

  void _showDeleteConfirmation(BuildContext context, MaxPullSessionEntity session) {
    showDialog(
      context: context,
      builder: (BuildContext context) => DeleteSessionDialog(session: session),
    );
  }
}