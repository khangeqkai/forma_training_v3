import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/navigation_state.dart';
import '../controllers/navigation_controller.dart';
import '../widgets/custom_bottom_navigation.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../add/presentation/pages/add_page.dart';
import '../../../analytics/presentation/pages/analytics_page.dart';
import '../../../schedule/presentation/pages/schedule_page.dart';
import '../../../social/presentation/pages/social_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';

class MainNavigationPage extends ConsumerStatefulWidget {
  const MainNavigationPage({super.key});

  @override
  ConsumerState<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends ConsumerState<MainNavigationPage> {
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    
    LoggerService.logSystemAction(
      action: 'main_navigation_initialized',
      feature: 'navigation',
      result: 'success',
      context: {'initial_index': 0, 'initial_tab': AppTab.home.label},
    );
  }

  @override
  void dispose() {
    LoggerService.logSystemAction(
      action: 'main_navigation_disposed',
      feature: 'navigation',
      result: 'success',
    );
    
    _pageController.dispose();
    super.dispose();
  }


  Widget _getCurrentScreen(AppTab currentTab) {
    switch (currentTab) {
      case AppTab.add:
        return const AddPage();
      case AppTab.home:
        return const HomePage();
      case AppTab.analytics:
        return const AnalyticsPage();
      case AppTab.social:
        return const SocialPage();
      case AppTab.profile:
        return const ProfilePage();
      case AppTab.schedule:
        return const SchedulePage();
    }
  }

  void _onTabSelected(AppTab tab) {
    final stopwatch = LoggerService.startPerformanceTracking('tab_transition', feature: 'navigation');
    final currentIndex = ref.read(navigationControllerProvider).currentIndex;
    
    LoggerService.logUserAction(
      action: 'tab_selected',
      feature: 'navigation',
      context: {
        'selected_tab': tab.label,
        'target_tab': tab.label,
        'current_index': currentIndex,
        'animation_enabled': true,
      },
    );
    
    ref.read(navigationControllerProvider.notifier).changeTab(tab);
    
    // End performance tracking after a brief delay to account for animation
    Future.delayed(const Duration(milliseconds: 300), () {
      LoggerService.endPerformanceTracking(
        stopwatch,
        'tab_transition',
        feature: 'navigation',
        result: 'success',
        context: {
          'target_tab': tab.label,
          'transition_type': 'fade_in',
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final navigationState = ref.watch(navigationControllerProvider);
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true, // Allow body to extend behind bottom nav
      resizeToAvoidBottomInset: false, // Prevent keyboard from resizing the body
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer, // Auth gradient start
              Theme.of(context).colorScheme.secondary,        // Auth gradient end
            ],
          ),
        ),
        child: Stack(
          children: [
            // Main content with proper padding to prevent navigation overlap
            Padding(
              padding: EdgeInsets.only(bottom: 96 + bottomPadding), // Account for Android navigation
              child: _getCurrentScreen(navigationState.currentTab),
            ),
            // Bottom navigation positioned above Android navigation
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPadding + AppSpacing.sm, // Position above system navigation
              child: CustomBottomNavigation(
                currentTab: navigationState.currentTab,
                onTabSelected: _onTabSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}