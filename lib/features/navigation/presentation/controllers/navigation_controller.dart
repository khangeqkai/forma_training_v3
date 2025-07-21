import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/navigation_state.dart';

part 'navigation_controller.g.dart';

@riverpod
class NavigationController extends _$NavigationController {
  @override
  NavigationState build() {
    
    return const NavigationState();
  }
  
  void changeTab(AppTab tab) {
    final previousTab = state.currentTab;
    
    
    // Track navigation patterns for analytics
    if (previousTab != tab) {
    } else {
    }
    
    state = state.copyWith(
      currentTab: tab,
      currentIndex: tab.index,
    );
  }
  
  void changeTabByIndex(int index) {
    
    final tab = AppTab.values.firstWhere(
      (tab) => tab.index == index,
      orElse: () {
        return AppTab.home;
      },
    );
    
    changeTab(tab);
  }
}