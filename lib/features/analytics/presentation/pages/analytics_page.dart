import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../widgets/sessions_list_widget.dart';
import '../widgets/filter_button_widget.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    
    // Load initial sessions when page is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paginatedSessionsControllerProvider.notifier).loadInitialSessions();
    });
  }

  @override
  void dispose() {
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
        bottom: false, // Let MainNavigationPage handle bottom padding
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
                  const FilterButtonWidget(),
                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                  // Pair Device button
                  const PairDeviceButton(),
                ],
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

              // Sessions List
              Expanded(
                child: SessionsListWidget(
                  scrollController: _scrollController,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
