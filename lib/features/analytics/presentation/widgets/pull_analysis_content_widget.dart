import '../analytics_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/pull_providers.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../domain/entities/pull_entity.dart';
import 'analytics_placeholders.dart';
import 'pulls_tab_view_widget.dart';

/// Widget to display pull analysis with tab-based navigation
/// Shows Overview tab with left vs right comparison, plus individual pull tabs
/// This widget maintains scroll position per tab when Analysis Window changes
/// by watching the base detected pulls provider and letting individual sections
/// recalculate their window-dependent metrics on demand.
class PullAnalysisContentWidget extends ConsumerWidget {
  final String sessionId;

  const PullAnalysisContentWidget({
    super.key,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch ONLY the base detected pulls (doesn't change with analysis window)
    final pullsAsync = ref.watch(detectedPullsProvider(sessionId));

    return ContentSwap(
      child: SizedBox.expand(
        key: ValueKey(pullsAsync.isLoading),
        child: _states(context, pullsAsync),
      ),
    );
  }

  Widget _states(BuildContext context, AsyncValue<List<PullEntity>> pullsAsync) {
    return pullsAsync.when(
      data: (pulls) {
        if (pulls.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xl,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: AppIconSizes.xl,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x50),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AnalyticsStrings.noPullsDetectedInThisSession,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    AnalyticsStrings.pullsAreDetectedWhenForceExceeds,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          );
        }

        // Use tab-based view with Overview and individual pulls
        return PullsTabViewWidget(pulls: pulls);
      },
      loading: () => const SessionContentPlaceholder(),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xl,
          ),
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
                AnalyticsStrings.failedToDetectPulls,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
