import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import '../../domain/entities/navigation_state.dart';
import '../controllers/navigation_controller.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../../../train/presentation/pages/train_page.dart';
import '../../../schedule/presentation/pages/schedule_page.dart';
import '../../../social/presentation/pages/social_page.dart';
import '../../../../core/services/logger_service.dart';

class MainNavigationPage extends ConsumerStatefulWidget {
  const MainNavigationPage({super.key});

  @override
  ConsumerState<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends ConsumerState<MainNavigationPage> {
  late PersistentTabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: 0);
    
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
    
    _controller.dispose();
    super.dispose();
  }

  List<Widget> _buildScreens() {
    return [
      const HomePage(),
      const HistoryPage(),
      const TrainPage(),
      const SchedulePage(),
      const SocialPage(),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return [
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.home),
        title: AppTab.home.label,
        activeColorPrimary: colorScheme.primary,
        inactiveColorPrimary: colorScheme.onSurface.withValues(alpha: 0.6),
        routeAndNavigatorSettings: RouteAndNavigatorSettings(
          initialRoute: '/home',
          routes: {
            '/home': (context) => const HomePage(),
          },
        ),
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.history),
        title: AppTab.history.label,
        activeColorPrimary: colorScheme.primary,
        inactiveColorPrimary: colorScheme.onSurface.withValues(alpha: 0.6),
        routeAndNavigatorSettings: RouteAndNavigatorSettings(
          initialRoute: '/history',
          routes: {
            '/history': (context) => const HistoryPage(),
          },
        ),
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.fitness_center),
        title: AppTab.train.label,
        activeColorPrimary: colorScheme.primary,
        inactiveColorPrimary: colorScheme.onSurface.withValues(alpha: 0.6),
        routeAndNavigatorSettings: RouteAndNavigatorSettings(
          initialRoute: '/train',
          routes: {
            '/train': (context) => const TrainPage(),
          },
        ),
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.schedule),
        title: AppTab.schedule.label,
        activeColorPrimary: colorScheme.primary,
        inactiveColorPrimary: colorScheme.onSurface.withValues(alpha: 0.6),
        routeAndNavigatorSettings: RouteAndNavigatorSettings(
          initialRoute: '/schedule',
          routes: {
            '/schedule': (context) => const SchedulePage(),
          },
        ),
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.people),
        title: AppTab.social.label,
        activeColorPrimary: colorScheme.primary,
        inactiveColorPrimary: colorScheme.onSurface.withValues(alpha: 0.6),
        routeAndNavigatorSettings: RouteAndNavigatorSettings(
          initialRoute: '/social',
          routes: {
            '/social': (context) => const SocialPage(),
          },
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final navigationState = ref.watch(navigationControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    
    // Sync controller index with navigation state
    if (_controller.index != navigationState.currentIndex) {
      _controller.index = navigationState.currentIndex;
    }

    return PersistentTabView(
      context,
      controller: _controller,
      screens: _buildScreens(),
      items: _navBarsItems(context),
      onItemSelected: (index) {
        final stopwatch = LoggerService.startPerformanceTracking('tab_transition', feature: 'navigation');
        final targetTab = AppTab.values.where((tab) => tab.index == index).firstOrNull;
        
        LoggerService.logUserAction(
          action: 'tab_selected',
          feature: 'navigation',
          context: {
            'selected_index': index,
            'target_tab': targetTab?.label ?? 'unknown',
            'current_index': navigationState.currentIndex,
            'animation_enabled': true,
          },
        );
        
        ref.read(navigationControllerProvider.notifier).changeTabByIndex(index);
        
        // End performance tracking after a brief delay to account for animation
        Future.delayed(const Duration(milliseconds: 300), () {
          LoggerService.endPerformanceTracking(
            stopwatch,
            'tab_transition',
            feature: 'navigation',
            result: 'success',
            context: {
              'target_tab': targetTab?.label ?? 'unknown',
              'transition_type': 'fade_in',
            },
          );
        });
      },
      backgroundColor: colorScheme.surface,
      handleAndroidBackButtonPress: true,
      resizeToAvoidBottomInset: true,
      stateManagement: true,
      hideNavigationBarWhenKeyboardAppears: true,
      popBehaviorOnSelectedNavBarItemPress: PopBehavior.all,
      padding: const EdgeInsets.only(top: 8),
      isVisible: true,
      animationSettings: const NavBarAnimationSettings(
        navBarItemAnimation: ItemAnimationSettings(
          duration: Duration(milliseconds: 400),
          curve: Curves.ease,
        ),
        screenTransitionAnimation: ScreenTransitionAnimationSettings(
          animateTabTransition: true,
          duration: Duration(milliseconds: 200),
          screenTransitionAnimationType: ScreenTransitionAnimationType.fadeIn,
        ),
      ),
      confineToSafeArea: true,
      navBarHeight: kBottomNavigationBarHeight,
      navBarStyle: NavBarStyle.style3, // Using style 3 as requested
    );
  }
}