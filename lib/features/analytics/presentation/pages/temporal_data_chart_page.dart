import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../widgets/statistics_content_widget.dart';
import '../widgets/temporal_chart_widget.dart';
import '../widgets/session_selector_widget.dart';
import '../widgets/common_ui_builders.dart';
import '../widgets/time_interval_dropdown.dart';

class TemporalDataChartPage extends ConsumerStatefulWidget {
  final String? sessionId;

  const TemporalDataChartPage({super.key, this.sessionId});

  @override
  ConsumerState<TemporalDataChartPage> createState() =>
      _TemporalDataChartPageState();
}

class _TemporalDataChartPageState extends ConsumerState<TemporalDataChartPage> {
  MaxPullSessionEntity? selectedSession;

  @override
  void initState() {
    super.initState();
    // Select specific session if provided, otherwise auto-select first session with temporal data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sessions = ref.read(maxPullSessionsProvider).value ?? [];
      if (sessions.isNotEmpty) {
        MaxPullSessionEntity? sessionToSelect;

        if (widget.sessionId != null) {
          // Try to find the specific session by ID
          try {
            sessionToSelect =
                sessions.firstWhere((s) => s.id == widget.sessionId);
          } catch (e) {
            // Session not found, fall back to auto-selection
            sessionToSelect = null;
          }
        }

        // If no specific session found or no sessionId provided, auto-select
        if (sessionToSelect == null && sessions.isNotEmpty) {
          // Prefer sessions with temporal data, but fallback to any session
          final sessionsWithData =
              sessions.where((s) => s.temporalDataBlob != null);
          sessionToSelect = sessionsWithData.isNotEmpty
              ? sessionsWithData.first
              : sessions.first;
        }

        setState(() {
          selectedSession = sessionToSelect;
        });
      }
      // If no sessions, selectedSession remains null and will show empty state
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(maxPullSessionsProvider);

    // Determine number of tabs based on whether selected session has temporal data
    final tabCount = (selectedSession?.temporalDataBlob != null) ? 2 : 1;

    return DefaultTabController(
      length: tabCount,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context)
                    .colorScheme
                    .primaryContainer, // Auth gradient start
                Theme.of(context).colorScheme.secondary, // Auth gradient end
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
                        'Max Pull',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .fontSize! *
                                  ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.w600,
                            ),
                      ),

                      // Session date/time
                      if (selectedSession != null)
                        Padding(
                          padding: EdgeInsets.only(
                              top: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.xs)),
                          child: Text(
                            CommonUIBuilders.formatSessionDateTime(selectedSession!.createdAt),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 0.8),
                                  fontSize: 16 *
                                      ResponsiveUtils.responsiveFontScale(
                                          context),
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                        ),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.md)),

                      // Tab Bar - conditionally show Chart tab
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
                          fontSize:
                              14 * ResponsiveUtils.responsiveFontScale(context),
                        ),
                        unselectedLabelStyle: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize:
                              14 * ResponsiveUtils.responsiveFontScale(context),
                        ),
                      ),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),

                      // Tab Content
                      Expanded(
                        child: sessionsAsync.when(
                          data: (sessions) => TabBarView(
                            children: [
                              _buildGeneralStatistics(context, sessions),
                              if (selectedSession?.temporalDataBlob != null)
                                _buildChartTab(context, sessions),
                            ],
                          ),
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (error, stack) =>
                              CommonUIBuilders.buildError(context, error.toString()),
                        ),
                      ),
                    ],
                  ),
                ),

                // Standardized back button
                StandardizedBackButton(
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChartTab(
      BuildContext context, List<MaxPullSessionEntity> sessions) {
    final sessionsWithData =
        sessions.where((s) => s.temporalDataBlob != null).toList();

    if (sessionsWithData.isEmpty) {
      return CommonUIBuilders.buildEmptyState(context);
    }

    // Auto-select session if not already selected
    if (selectedSession == null && sessionsWithData.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            selectedSession = widget.sessionId != null
                ? sessionsWithData.firstWhere((s) => s.id == widget.sessionId,
                    orElse: () => sessionsWithData.first)
                : sessionsWithData.first;
          });
        }
      });
    }

    if (selectedSession == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show chart with dropdown for time interval selection
    return selectedSession!.temporalDataBlob != null
        ? Column(
            children: [
              // Time interval dropdown
              const Center(
                child: TimeIntervalDropdown(),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              // Chart
              Expanded(
                child: TemporalChartWidget(session: selectedSession!),
              ),
            ],
          )
        : const Center(child: Text('No temporal data available'));
  }

  Widget _buildGeneralStatistics(
      BuildContext context, List<MaxPullSessionEntity> sessions) {
    if (sessions.isEmpty) {
      return CommonUIBuilders.buildEmptyState(context);
    }

    // Auto-select session if not already selected
    if (selectedSession == null && sessions.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            selectedSession = widget.sessionId != null
                ? sessions.firstWhere((s) => s.id == widget.sessionId,
                    orElse: () => sessions.first)
                : sessions.first;
          });
        }
      });
    }

    if (selectedSession == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Session selector - only show if no specific session provided and multiple sessions exist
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
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

        // Statistics content - show basic statistics even without temporal data
        Expanded(
          child: StatisticsContentWidget(session: selectedSession!),
        ),
      ],
    );
  }
}