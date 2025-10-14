import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../controllers/pull_navigation_controller.dart';
import '../providers/pull_providers.dart';
import 'pull_navigation_widget.dart';
import 'pull_overview_card_widget.dart';
import 'contact_strength_section_widget.dart';
import 'rising_phase_section_widget.dart';
import 'time_near_peak_section_widget.dart';
import 'sustainable_force_section_widget.dart';

/// Stateful widget to display pull analysis with preserved scroll position
/// This widget maintains its scroll position when the Analysis Window changes
/// by watching the base detected pulls provider and letting individual sections
/// recalculate their window-dependent metrics on demand.
class PullAnalysisContentWidget extends ConsumerStatefulWidget {
  final String blobHash;

  const PullAnalysisContentWidget({
    super.key,
    required this.blobHash,
  });

  @override
  ConsumerState<PullAnalysisContentWidget> createState() =>
      _PullAnalysisContentWidgetState();
}

class _PullAnalysisContentWidgetState
    extends ConsumerState<PullAnalysisContentWidget>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    // Watch ONLY the base detected pulls (doesn't change with analysis window)
    final pullsAsync = ref.watch(detectedPullsProvider(widget.blobHash));

    // Always return a stable SingleChildScrollView - don't recreate it
    return SingleChildScrollView(
      key: const PageStorageKey('pull_analysis_scroll'),
      controller: _scrollController,
      child: pullsAsync.when(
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

          // Watch current pull navigation
          final currentPullIndex = ref.watch(pullNavigationControllerProvider);

          // Ensure index is within bounds
          final safeIndex = currentPullIndex.clamp(0, pulls.length - 1);
          final currentPull = pulls[safeIndex];

          return Column(
            children: [
              // Pull navigation at top
              PullNavigationWidget(
                totalPulls: pulls.length,
                currentPullIndex: safeIndex,
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Overview card with peak force and basic info
              PullOverviewCardWidget(pull: currentPull),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Contact Strength section (independent metric)
              ContactStrengthSectionWidget(pull: currentPull),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Rising Phase section (independent metric)
              RisingPhaseSectionWidget(pull: currentPull),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Time Near Peak section (independent metric)
              TimeNearPeakSectionWidget(pull: currentPull),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Sustainable Force section (depends on Analysis Window)
              SustainableForceSectionWidget(pull: currentPull),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
            ],
          );
        },
        loading: () => Center(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
            ),
            child: const CircularProgressIndicator(),
          ),
        ),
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
      ),
    );
  }
}
