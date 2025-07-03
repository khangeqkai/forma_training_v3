import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/navigation_state.dart';
import '../../../../core/services/logger_service.dart';

part 'navigation_controller.g.dart';

@riverpod
class NavigationController extends _$NavigationController {
  @override
  NavigationState build() {
    LoggerService.logSystemAction(
      action: 'navigation_controller_initialized',
      feature: 'navigation',
      result: 'success',
      context: {'initial_tab': AppTab.home.label},
    );
    
    return const NavigationState();
  }
  
  void changeTab(AppTab tab) {
    final previousTab = state.currentTab;
    final previousIndex = state.currentIndex;
    
    LoggerService.logUserAction(
      action: 'tab_changed',
      feature: 'navigation',
      context: {
        'from_tab': previousTab.label,
        'to_tab': tab.label,
        'from_index': previousIndex,
        'to_index': tab.index,
        'is_same_tab': previousTab == tab,
      },
    );
    
    // Track navigation patterns for analytics
    if (previousTab != tab) {
      LoggerService.logBusinessEvent(
        event: 'navigation_flow',
        feature: 'navigation',
        result: 'success',
        context: {
          'navigation_pattern': '${previousTab.label}_to_${tab.label}',
          'tab_sequence': [previousTab.label, tab.label],
        },
      );
    } else {
      LoggerService.debug('NavigationController: User tapped same tab (${tab.label})');
    }
    
    state = state.copyWith(
      currentTab: tab,
      currentIndex: tab.index,
    );
  }
  
  void changeTabByIndex(int index) {
    LoggerService.logSystemAction(
      action: 'tab_change_by_index',
      feature: 'navigation',
      context: {
        'requested_index': index,
        'current_index': state.currentIndex,
      },
      result: 'initiated',
    );
    
    final tab = AppTab.values.firstWhere(
      (tab) => tab.index == index,
      orElse: () {
        LoggerService.logError(
          action: 'tab_change_by_index',
          feature: 'navigation',
          errorMessage: 'Invalid tab index requested',
          context: {
            'requested_index': index,
            'valid_indices': AppTab.values.map((t) => t.index).toList(),
            'fallback_tab': AppTab.home.label,
          },
        );
        return AppTab.home;
      },
    );
    
    changeTab(tab);
  }
}