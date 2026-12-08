import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../widgets/statistics_content_widget.dart';
import '../widgets/session_selector_widget.dart';
import '../widgets/common_ui_builders.dart';
import '../widgets/pull_analysis_content_widget.dart';
import '../widgets/session_export_button.dart';
import '../../../../core/theme/typography.dart';

class TemporalDataChartPage extends ConsumerStatefulWidget {
  final String? sessionId;
  final String? sessionType; // 'max_pull' or 'training'

  const TemporalDataChartPage({
    super.key,
    this.sessionId,
    this.sessionType,
  });

  @override
  ConsumerState<TemporalDataChartPage> createState() =>
      _TemporalDataChartPageState();
}

class _TemporalDataChartPageState extends ConsumerState<TemporalDataChartPage>
    with SingleTickerProviderStateMixin {
  late TabController _topLevelTabController;

  @override
  void initState() {
    super.initState();
    // Initialize top-level tab controller (Max Pull / Training)
    _topLevelTabController = TabController(length: 2, vsync: this);

    // Set initial tab based on sessionType
    if (widget.sessionType == 'training') {
      _topLevelTabController.index = 1;
    }
  }

  @override
  void dispose() {
    _topLevelTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If a specific sessionId is provided, show only that session's analytics
    // Otherwise, show the top-level tabs for browsing all sessions
    if (widget.sessionId != null) {
      return _buildSingleSessionView(context);
    }

    return _buildMultiSessionView(context);
  }

  // Single session view - shows only the selected session's analytics
  Widget _buildSingleSessionView(BuildContext context) {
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
                      'Session Analytics',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .fontSize! *
                                ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.w600,
                          ),
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md)),

                    // Show the max pull analytics directly
                    Expanded(
                      child: _MaxPullAnalyticsTab(sessionId: widget.sessionId),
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

  // Multi-session view - shows top-level tabs for Max Pull / Training
  Widget _buildMultiSessionView(BuildContext context) {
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
                      'Analytics',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .fontSize! *
                                ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.w600,
                          ),
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md)),

                    // Top-level Tab Bar (Max Pull / Training)
                    TabBar(
                      controller: _topLevelTabController,
                      tabs: const [
                        Tab(text: 'Max Pull'),
                        Tab(text: 'Training'),
                      ],
                      labelColor: Theme.of(context).colorScheme.primary,
                      unselectedLabelColor: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                      indicatorColor: Theme.of(context).colorScheme.primary,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize:
                            GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height14,
                      ),
                      unselectedLabelStyle: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize:
                            GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height14,
                      ),
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.sm)),

                    // Top-level Tab Content
                    Expanded(
                      child: TabBarView(
                        controller: _topLevelTabController,
                        children: [
                          _MaxPullAnalyticsTab(sessionId: widget.sessionId),
                          _TrainingAnalyticsTab(sessionId: widget.sessionId),
                        ],
                      ),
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

// Max Pull Analytics Tab - extracted from original implementation
class _MaxPullAnalyticsTab extends ConsumerStatefulWidget {
  final String? sessionId;

  const _MaxPullAnalyticsTab({this.sessionId});

  @override
  ConsumerState<_MaxPullAnalyticsTab> createState() =>
      __MaxPullAnalyticsTabState();
}

class __MaxPullAnalyticsTabState extends ConsumerState<_MaxPullAnalyticsTab> {
  MaxPullSessionEntity? selectedSession;

  @override
  void initState() {
    super.initState();
    // Don't preselect session in initState - let the build method handle it
    // This ensures we wait for the provider to load
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(maxPullSessionsProvider);

    return sessionsAsync.when(
      data: (sessions) {
        // `selectedSession` is a copy taken when it was picked; edits (such as
        // a new note) reload the list, so export the current version of it.
        // Null once the session no longer exists.
        final currentSession = selectedSession == null
            ? null
            : sessions.where((s) => s.id == selectedSession!.id).firstOrNull;

        // Select session when data loads
        if (selectedSession == null && sessions.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _selectInitialSession(sessions);
          });
        }

        final tabCount = (selectedSession?.temporalDataBlob != null) ? 2 : 1;

        return DefaultTabController(
          length: tabCount,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Session date/time
              if (selectedSession != null)
                Padding(
                  padding: EdgeInsets.only(
                      bottom:
                          ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          CommonUIBuilders.formatSessionDateTime(
                              selectedSession!.createdAt),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.8),
                                fontSize: GridTypography.size16 *
                                    ResponsiveUtils.responsiveFontScale(context),
                                height: GridTypography.height16,
                                fontWeight: FontWeight.w400,
                              ),
                        ),
                      ),
                      if (currentSession != null)
                        SessionExportButton.maxPull(session: currentSession),
                    ],
                  ),
                ),

              // Sub-level Tab Bar (General Statistics / Chart)
              TabBar(
                tabs: [
                  const Tab(text: 'General Statistics'),
                  if (selectedSession?.temporalDataBlob != null)
                    const Tab(text: 'Chart'),
                ],
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
                indicatorColor: Theme.of(context).colorScheme.primary,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height14,
                ),
                unselectedLabelStyle: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height14,
                ),
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

              // Tab Content
              Expanded(
                child: TabBarView(
                  children: [
                    _buildGeneralStatistics(context, sessions),
                    if (selectedSession?.temporalDataBlob != null)
                      _buildChartTab(context, sessions),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          CommonUIBuilders.buildError(context, error.toString()),
    );
  }

  void _selectInitialSession(List<MaxPullSessionEntity> sessions) {
    MaxPullSessionEntity? sessionToSelect;

    if (widget.sessionId != null) {
      try {
        sessionToSelect = sessions.firstWhere((s) => s.id == widget.sessionId);
      } catch (e) {
        sessionToSelect = null;
      }
    }

    if (sessionToSelect == null && sessions.isNotEmpty) {
      final sessionsWithData =
          sessions.where((s) => s.temporalDataBlob != null);
      sessionToSelect = sessionsWithData.isNotEmpty
          ? sessionsWithData.first
          : sessions.first;
    }

    if (sessionToSelect != null) {
      setState(() {
        selectedSession = sessionToSelect;
      });
    }
  }

  Widget _buildChartTab(
      BuildContext context, List<MaxPullSessionEntity> sessions) {
    final sessionsWithData =
        sessions.where((s) => s.temporalDataBlob != null).toList();

    if (sessionsWithData.isEmpty) {
      return CommonUIBuilders.buildEmptyState(context);
    }

    if (selectedSession?.temporalDataBlob == null) {
      return const Center(child: Text('No temporal data available'));
    }

    final blobHash = selectedSession!.temporalDataBlob!.hashCode.toString();

    return PullAnalysisContentWidget(
      key: ValueKey(blobHash),
      blobHash: blobHash,
    );
  }

  Widget _buildGeneralStatistics(
      BuildContext context, List<MaxPullSessionEntity> sessions) {
    if (sessions.isEmpty) {
      return CommonUIBuilders.buildEmptyState(context);
    }

    if (selectedSession == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        if (widget.sessionId == null && sessions.length > 1)
          SessionSelectorWidget(
            sessions: sessions,
            selectedSession: selectedSession,
            onSessionSelected: (session) {
              setState(() {
                selectedSession = session;
              });
            },
          ),
        if (widget.sessionId == null && sessions.length > 1)
          SizedBox(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        Expanded(
          child: StatisticsContentWidget(session: selectedSession!),
        ),
      ],
    );
  }
}

// Training Analytics Tab - NEW
class _TrainingAnalyticsTab extends ConsumerWidget {
  final String? sessionId;

  const _TrainingAnalyticsTab({this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Text(
            'Training Analytics',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
            ),
            child: Text(
              'Training session analytics ready to display!\n\nNext step: Run build_runner to generate entity code',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.7),
                  ),
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          Container(
            padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'dart run build_runner build',
              style: TextStyle(
                fontFamily: 'monospace',
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size14,
                height: GridTypography.height14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}