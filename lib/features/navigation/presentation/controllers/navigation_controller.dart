import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/navigation_state.dart';
import '../../../../core/services/logger_service.dart';

part 'navigation_controller.g.dart';

@riverpod
class NavigationController extends _$NavigationController {
  @override
  NavigationState build() {
    return const NavigationState();
  }
  
  void changeTab(AppTab tab) {
    LoggerService.info('NavigationController: Changing tab to ${tab.label}');
    state = state.copyWith(
      currentTab: tab,
      currentIndex: tab.index,
    );
  }
  
  void changeTabByIndex(int index) {
    final tab = AppTab.values.firstWhere(
      (tab) => tab.index == index,
      orElse: () => AppTab.home,
    );
    changeTab(tab);
  }
}