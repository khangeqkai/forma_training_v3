import '../analytics_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../widgets/statistics_content_widget.dart';
import '../widgets/common_ui_builders.dart';
import '../widgets/pull_analysis_content_widget.dart';
import '../widgets/session_export_button.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failures.dart';

/// One max pull session's analytics: general statistics and, when the
/// session recorded force samples, its chart.
class TemporalDataChartPage extends StatelessWidget {
  final String sessionId;

  const TemporalDataChartPage({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context) {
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
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.pageContent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.pageContent)),

                    // Title
                    Text(
                      AppStrings.maxPull,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md)),

                    // Show the max pull analytics directly
                    Expanded(
                      child: _MaxPullAnalyticsTab(sessionId: sessionId),
                    ),
                  ],
                ),
              ),

              // Standardized back button
              UnifiedBottomBar.backOnly(
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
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
                padding: EdgeInsets.only(
                    bottom:
                        ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        CommonUIBuilders.formatSessionDateTime(session.createdAt),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: AppOpacity.x80),
                              fontWeight: FontWeight.w400,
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
                  const Tab(text: AnalyticsStrings.generalStatistics),
                  if (hasChart) const Tab(text: AnalyticsStrings.chart),
                ],
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: AppOpacity.x60),
                indicatorColor: Theme.of(context).colorScheme.primary,
                labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w400,
                ),
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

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
      loading: () => const Center(child: CircularProgressIndicator()),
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
