import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../providers/training_session_analytics_providers.dart';
import '../providers/training_insights_provider.dart';
import '../widgets/training_session_overview_widget.dart';
import '../widgets/unified_session_analytics_card_widget.dart';

class TrainingSessionOverviewPage extends ConsumerWidget {
  final String sessionId;

  const TrainingSessionOverviewPage({
    super.key,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(trainingSessionByIdProvider(sessionId));
    final insightsAsync = ref.watch(trainingInsightsProvider(sessionId));
    final breakdownAsync = ref.watch(trainingBreakdownBySessionProvider(sessionId));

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
              sessionAsync.when(
                data: (session) {
                  if (session == null) {
                    return _buildErrorState(context, 'Session not found');
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Padding(
                        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        child: Text(
                          'Training Session Analytics',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      // Analytics content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                            0,
                            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg) + 80,
                          ),
                          child: Column(
                            children: [
                              // Unified Session Analytics Card
                              breakdownAsync.when(
                                data: (breakdownRecords) {
                                  return insightsAsync.when(
                                    data: (insights) {
                                      return Column(
                                        children: [
                                          UnifiedSessionAnalyticsCardWidget(
                                            session: session,
                                            breakdownRecords: breakdownRecords,
                                            insights: insights,
                                          ),
                                          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
                                        ],
                                      );
                                    },
                                    loading: () => const Center(child: CircularProgressIndicator()),
                                    error: (_, __) {
                                      // If insights fail, still show card without insights
                                      return Column(
                                        children: [
                                          UnifiedSessionAnalyticsCardWidget(
                                            session: session,
                                            breakdownRecords: breakdownRecords,
                                            insights: null,
                                          ),
                                          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
                                        ],
                                      );
                                    },
                                  );
                                },
                                loading: () => const Center(child: CircularProgressIndicator()),
                                error: (_, __) => const SizedBox.shrink(),
                              ),

                              // Set-by-Set Breakdown and Notes
                              TrainingSessionOverviewWidget(session: session),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                error: (error, stack) {
                  // Debug logging
                  print('❌ [TrainingSessionOverview] Error loading session: $error');
                  print('❌ [TrainingSessionOverview] Stack trace: $stack');
                  return _buildErrorState(context, 'Failed to load session: $error');
                },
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

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, 64),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          Text(
            message,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
          ),
        ],
      ),
    );
  }
}
