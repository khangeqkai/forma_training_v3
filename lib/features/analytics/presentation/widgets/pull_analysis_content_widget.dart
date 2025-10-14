import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../providers/pull_providers.dart';
import 'pulls_tab_view_widget.dart';

/// Widget to display pull analysis with tab-based navigation
/// Shows Overview tab with left vs right comparison, plus individual pull tabs
/// This widget maintains scroll position per tab when Analysis Window changes
/// by watching the base detected pulls provider and letting individual sections
/// recalculate their window-dependent metrics on demand.
class PullAnalysisContentWidget extends ConsumerWidget {
  final String blobHash;

  const PullAnalysisContentWidget({
    super.key,
    required this.blobHash,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch ONLY the base detected pulls (doesn't change with analysis window)
    final pullsAsync = ref.watch(detectedPullsProvider(blobHash));

    return pullsAsync.when(
      data: (pulls) {
        if (pulls.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: ResponsiveUtils.responsiveIconSize(context, 48),
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  Text(
                    'No pulls detected in this session',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                  Text(
                    'Pulls are detected when force exceeds 5kg',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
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
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
          ),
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
                'Failed to detect pulls',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error.withValues(alpha: 0.7),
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
