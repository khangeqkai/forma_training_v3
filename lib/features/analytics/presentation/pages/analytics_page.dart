import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/component_heights.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/usecases/delete_max_pull_session_usecase.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../controllers/session_filter_controller.dart';
import '../widgets/session_filter_dialog.dart';
import 'temporal_data_chart_page.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    
    // Load initial sessions when page is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paginatedSessionsControllerProvider.notifier).loadInitialSessions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      // Load more when user scrolls to within 200px of the bottom
      ref.read(paginatedSessionsControllerProvider.notifier).loadMoreSessions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),

              // Header section with title, filter button, and pair device button
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title - give it more space
                  Expanded(
                    child: Text(
                      'Analytics',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                            ResponsiveUtils.responsiveFontScale(context),
                        height: 1.0,
                      ),
                    ),
                  ),

                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                  // Filter button
                  _buildFilterButton(context),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                  // Pair Device button
                  const PairDeviceButton(),
                ],
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Tab Bar
              TabBar(
                controller: _tabController,
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                indicatorColor: Theme.of(context).colorScheme.primary,
                indicatorWeight: 2.0,
                labelStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'Benchmark'),
                  Tab(text: 'Training'),
                ],
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Tab Bar View
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBenchmarkTab(context),
                    _buildTrainingTab(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBenchmarkTab(BuildContext context) {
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
      controller: _scrollController,
      child: Column(
        children: [
          // Sessions list
          ...state.sessions.map((session) => Column(
            children: [
              _buildSessionCard(context, session),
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

  Widget _buildSessionCard(BuildContext context, MaxPullSessionEntity session) {
    final sessionTitle = 'Max Pull - ${_formatDate(session.createdAt)}';
    
    return SizedBox(
      height: ResponsiveUtils.isSmallMobile(context) 
          ? AppComponentHeights.trainingCardSmall 
          : AppComponentHeights.trainingCardStandard,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _navigateToSessionDetail(context, session),
                borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.lg
                        : AppSpacing.xl,
                    vertical: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.md
                        : AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      // Device icon
                      SizedBox(
                        width: ResponsiveUtils.isSmallMobile(context) ? 28 : 32,
                        height: ResponsiveUtils.isSmallMobile(context) ? 28 : 32,
                        child: Icon(
                          Icons.fitness_center,
                          color: Theme.of(context).colorScheme.primary,
                          size: ResponsiveUtils.isSmallMobile(context) ? 20 : 24,
                        ),
                      ),

                      SizedBox(
                          width: ResponsiveUtils.isMobile(context)
                              ? AppSpacing.md
                              : AppSpacing.lg),

                      // Session details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Session title
                            Text(
                              sessionTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontSize:
                                        (ResponsiveUtils.isSmallMobile(context)
                                                ? 16
                                                : 18) *
                                            ResponsiveUtils.responsiveFontScale(
                                                context),
                                    color: Theme.of(context).colorScheme.primary,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            
                            const SizedBox(height: 2),
                            
                            // Device info with color dot
                            if (session.deviceName != null)
                              Row(
                                children: [
                                  // Device color dot
                                  if (session.deviceColorHex != null) ...[
                                    Container(
                                      width: ResponsiveUtils.isSmallMobile(context) ? 6 : 8,
                                      height: ResponsiveUtils.isSmallMobile(context) ? 6 : 8,
                                      decoration: BoxDecoration(
                                        color: _parseDeviceColor(session.deviceColorHex!),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                                          width: 0.5,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
                                  ],
                                  // Device name and size
                                  Expanded(
                                    child: Text(
                                      _buildDeviceDisplayText(session),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize:
                                                (ResponsiveUtils.isSmallMobile(context)
                                                        ? 10
                                                        : 11) *
                                                    ResponsiveUtils.responsiveFontScale(
                                                        context),
                                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                            height: 1.2,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            
                            const SizedBox(height: 4),
                            
                            // Max pull values
                            Text(
                              'Left: ${session.maxPullLeft.toStringAsFixed(1)}kg • Right: ${session.maxPullRight.toStringAsFixed(1)}kg',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontSize:
                                        (ResponsiveUtils.isSmallMobile(context)
                                                ? 11
                                                : 12) *
                                            ResponsiveUtils.responsiveFontScale(
                                                context),
                                    color: Theme.of(context).colorScheme.primary,
                                    height: 1.2,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            
                            // Notes if available
                            if (session.notes?.isNotEmpty == true) ...[
                              const SizedBox(height: 2),
                              Text(
                                session.notes!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontSize:
                                          (ResponsiveUtils.isSmallMobile(context)
                                                  ? 10
                                                  : 11) *
                                              ResponsiveUtils.responsiveFontScale(
                                                  context),
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                                      height: 1.2,
                                    ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Delete button
                      GestureDetector(
                        onTap: () => _showDeleteConfirmation(context, session),
                        child: Container(
                          width: ResponsiveUtils.responsiveIconSize(context, 40),
                          height: ResponsiveUtils.responsiveIconSize(context, 40),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 8)),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                            size: ResponsiveUtils.responsiveIconSize(context, 24),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrainingTab(BuildContext context) {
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
            'Training Analytics',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Text(
            'Coming Soon',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No chart data available for this session'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  void _showDeleteConfirmation(BuildContext context, MaxPullSessionEntity session) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: 450,
                    minHeight: 200,
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.primaryContainer.withValues(alpha: 0.9),
                        colorScheme.secondary.withValues(alpha: 0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: GradientBoxBorder(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primary.withValues(alpha: 0.5),
                          colorScheme.secondaryContainer.withValues(alpha: 0.5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Delete Icon
                        Container(
                          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colorScheme.errorContainer.withValues(alpha: 0.3),
                                colorScheme.error.withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            color: colorScheme.error,
                            size: ResponsiveUtils.responsiveIconSize(context, 32),
                          ),
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Title
                        Text(
                          'Delete Session',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        
                        // Content
                        Text(
                          'Are you sure you want to delete this session?',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.8),
                            fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Session info container
                        Container(
                          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                colorScheme.error.withValues(alpha: 0.05),
                                colorScheme.errorContainer.withValues(alpha: 0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colorScheme.error.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Max Pull - ${_formatDate(session.createdAt)}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.error,
                                  fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                                      ResponsiveUtils.responsiveFontScale(context),
                                ),
                              ),
                              if (session.deviceName != null) ...[
                                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                                Text(
                                  'Device: ${session.deviceName}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.error.withValues(alpha: 0.8),
                                    fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) *
                                        ResponsiveUtils.responsiveFontScale(context),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        
                        // Warning text
                        Text(
                          'This action cannot be undone.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.error,
                            fontWeight: FontWeight.w600,
                            fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Action Buttons
                        Row(
                          children: [
                            // Cancel Button
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('No'),
                              ),
                            ),
                            
                            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                            
                            // Delete Button
                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  _deleteSession(context, session);
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: colorScheme.error,
                                  foregroundColor: colorScheme.onError,
                                ),
                                child: const Text('Delete'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteSession(BuildContext context, MaxPullSessionEntity session) async {
    // Extract context values before async operations
    final messenger = ScaffoldMessenger.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    
    try {
      if (!mounted) return;
      
      final deleteUseCase = ref.read(deleteMaxPullSessionUsecaseProvider);
      final result = await deleteUseCase.call(
        DeleteMaxPullSessionParams(sessionId: session.id),
      );
      
      if (!mounted) return;
      
      result.fold(
        (failure) {
          // Show error message
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                'Failed to delete session: ${failure.message}',
                style: TextStyle(color: colorScheme.onError),
              ),
              backgroundColor: colorScheme.error,
            ),
          );
        },
        (_) {
          // Show success message
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                'Session deleted successfully',
                style: TextStyle(color: colorScheme.onPrimary),
              ),
              backgroundColor: colorScheme.primary,
            ),
          );
          
          // Remove the session from the paginated controller
          ref.read(paginatedSessionsControllerProvider.notifier).removeSession(session.id);
        },
      );
    } catch (e) {
      if (!mounted) return;
      
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'An error occurred: $e',
            style: TextStyle(color: colorScheme.onError),
          ),
          backgroundColor: colorScheme.error,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  }

  String _buildDeviceDisplayText(MaxPullSessionEntity session) {
    String displayText = session.deviceName ?? '';
    
    // Add size if available
    if (session.deviceSizeMm != null) {
      displayText += ', ${session.deviceSizeMm!.toStringAsFixed(0)}mm';
    }
    
    return displayText;
  }

  Widget _buildFilterButton(BuildContext context) {
    final filter = ref.watch(sessionFilterControllerProvider);
    final hasActiveFilters = filter.hasActiveFilters;
    final activeFilterCount = filter.activeFilterCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: hasActiveFilters 
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
            border: Border.all(
              color: hasActiveFilters 
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
                  : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showFilterDialog(context),
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
              ),
              child: Padding(
                padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
                child: Icon(
                  Icons.filter_list,
                  size: ResponsiveUtils.responsiveIconSize(context, 24),
                  color: hasActiveFilters 
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ),
        
        // Active filter count badge
        if (hasActiveFilters && activeFilterCount > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  activeFilterCount.toString(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onPrimary,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const SessionFilterDialog(),
    );
  }

  Color _parseDeviceColor(String colorHex) {
    try {
      String hex = colorHex.replaceAll('#', ''); // Remove # if present
      if (hex.length == 6) {
        hex = 'FF$hex'; // Add alpha if missing (fully opaque)
      } else if (hex.length != 8) {
        // Invalid hex, return default color
        return Theme.of(context).colorScheme.primary;
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      // Fall back to default color if parsing fails
      return Theme.of(context).colorScheme.primary;
    }
  }
}
