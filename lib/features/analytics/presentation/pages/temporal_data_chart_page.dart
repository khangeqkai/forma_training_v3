import '../analytics_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../widgets/analytics_placeholders.dart';
import '../widgets/statistics_content_widget.dart';
import '../widgets/common_ui_builders.dart';
import '../widgets/pull_analysis_content_widget.dart';
import '../widgets/session_export_button.dart';
import '../widgets/delete_session_dialog.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../../core/widgets/glass_dialog_route.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failures.dart';

/// One max pull session's analytics: general statistics and, when the
/// session recorded force samples, its chart.
class TemporalDataChartPage extends ConsumerWidget {
  final String sessionId;

  const TemporalDataChartPage({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageContent,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                        height: AppSpacing.pageContent),

                    // Title
                    Text(
                      AppStrings.maxPull,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),

                    const SizedBox(
                        height: AppSpacing.md),

                    // Show the max pull analytics directly
                    Expanded(
                      child: _MaxPullAnalyticsTab(sessionId: sessionId),
                    ),
                  ],
                ),
              ),

              // Back, and delete once the session is loaded
              ref.watch(maxPullSessionByIdProvider(sessionId)).maybeWhen(
                    data: (session) => UnifiedBottomBar.backAndDelete(
                      onBack: () => Navigator.of(context).pop(),
                      onDelete: () => _showDeleteDialog(context, session),
                    ),
                    orElse: () => UnifiedBottomBar.backOnly(
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  /// Asks first; after the delete the list (already updated) is shown again.
  /// The delete finishes after the dialog has closed, so the page is held by
  /// its route, not its context: if the user already left, nothing is popped.
  void _showDeleteDialog(BuildContext context, MaxPullSessionEntity session) {
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    showGlassDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => DeleteSessionDialog(
        session: session,
        onDeleted: () {
          if (route == null || !route.isActive) return;
          if (route.isCurrent) {
            navigator.pop();
          } else {
            navigator.removeRoute(route);
          }
        },
      ),
    );
  }
}

class _MaxPullAnalyticsTab extends ConsumerWidget {
  final String sessionId;

  const _MaxPullAnalyticsTab({required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Loaded by id, so a session of any age opens; reloaded after edits
    // (such as a new note) so it shows and exports the current version.
    final sessionAsync = ref.watch(maxPullSessionByIdProvider(sessionId));

    return ContentSwap(
      child: SizedBox.expand(
        key: ValueKey(sessionAsync.isLoading),
        child: _states(context, sessionAsync),
      ),
    );
  }

  Widget _states(
      BuildContext context, AsyncValue<MaxPullSessionEntity> sessionAsync) {
    return sessionAsync.when(
      data: (session) {
        final hasChart = session.temporalDataBlob != null;

        return DefaultTabController(
          length: hasChart ? 2 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Session date/time
              Padding(
                padding: const EdgeInsets.only(
                    bottom:
                        AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        CommonUIBuilders.formatSessionDateTime(session.createdAt),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ),
                    SessionExportButton.maxPull(session: session),
                  ],
                ),
              ),

              // Sub-level Tab Bar (General Statistics / Chart)
              TabBar(
                tabs: [
                  const Tab(text: AnalyticsStrings.summary),
                  if (hasChart) const Tab(text: AnalyticsStrings.chart),
                ],
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: AppOpacity.x60),
                indicatorColor: Theme.of(context).colorScheme.primary,
                labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontWeight: AppFontWeight.emphasis,
                ),
                unselectedLabelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Tab Content
              Expanded(
                child: TabBarView(
                  children: [
                    StatisticsContentWidget(session: session),
                    if (hasChart)
                      PullAnalysisContentWidget(
                        key: ValueKey(session.id),
                        sessionId: session.id,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SessionContentPlaceholder(),
      error: (error, stack) => CommonUIBuilders.buildError(
          context,
          error is Failure && error.code == 'max_pull_session_not_found'
              ? AnalyticsStrings.sessionNotFound
              : error is Failure
                  ? error.message
                  : error.toString()),
    );
  }
}
