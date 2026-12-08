import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/services/session_overview_calculator_service.dart';
import 'session_overview_widget.dart';
import 'pull_overview_card_widget.dart';
import 'contact_strength_section_widget.dart';
import 'rising_phase_section_widget.dart';
import 'time_near_peak_section_widget.dart';
import 'sustainable_force_section_widget.dart';
import '../../../../core/theme/typography.dart';

/// Tab-based view for pulls with Overview tab and individual pull tabs
class PullsTabViewWidget extends ConsumerStatefulWidget {
  final List<PullEntity> pulls;

  const PullsTabViewWidget({
    super.key,
    required this.pulls,
  });

  @override
  ConsumerState<PullsTabViewWidget> createState() => _PullsTabViewWidgetState();
}

class _PullsTabViewWidgetState extends ConsumerState<PullsTabViewWidget>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // +1 for Overview tab
    _tabController = TabController(length: widget.pulls.length + 1, vsync: this);
  }

  @override
  void didUpdateWidget(PullsTabViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recreate tab controller if number of pulls changed
    if (oldWidget.pulls.length != widget.pulls.length) {
      _tabController.dispose();
      _tabController = TabController(length: widget.pulls.length + 1, vsync: this);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final overview = SessionOverviewCalculatorService.calculate(widget.pulls);

    return Column(
      children: [
        // Tab Bar
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            // Overview tab
            Tab(
              child: Text(
                'Overview',
                style: TextStyle(
                  fontSize: GridTypography.size13 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Individual pull tabs
            ...List.generate(widget.pulls.length, (index) {
              final pull = widget.pulls[index];
              final handLabel = pull.hand.name.substring(0, 1).toUpperCase(); // L or R
              final handColor = pull.hand.name == 'left' ? Colors.blue : Colors.red;

              return Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${index + 1}/${widget.pulls.length}',
                      style: TextStyle(
                        fontSize: GridTypography.size13 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: handColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        handLabel,
                        style: TextStyle(
                          fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                          height: GridTypography.height11,
                          fontWeight: FontWeight.w700,
                          color: handColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          indicatorColor: Theme.of(context).colorScheme.primary,
        ),

        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

        // Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Overview tab
              SessionOverviewWidget(
                overview: overview,
                onPullTap: (pullIndex) {
                  // Navigate to pull tab (+1 because of overview tab)
                  _tabController.animateTo(pullIndex + 1);
                },
              ),
              // Individual pull tabs
              ...widget.pulls.map((pull) => _buildPullDetailTab(pull)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPullDetailTab(PullEntity pull) {
    return SingleChildScrollView(
      key: PageStorageKey('pull_${pull.pullNumber}'),
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        children: [
          // Overview card with peak force and basic info
          PullOverviewCardWidget(pull: pull),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Contact Strength section (independent metric)
          ContactStrengthSectionWidget(pull: pull),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Rising Phase section (independent metric)
          RisingPhaseSectionWidget(pull: pull),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Time Near Peak section (independent metric)
          TimeNearPeakSectionWidget(pull: pull),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Sustainable Force section (depends on Analysis Window)
          SustainableForceSectionWidget(pull: pull),

          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
        ],
      ),
    );
  }
}
