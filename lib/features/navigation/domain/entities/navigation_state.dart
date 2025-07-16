import 'package:freezed_annotation/freezed_annotation.dart';

part 'navigation_state.freezed.dart';

enum AppTab {
  add('Add'),
  home('Home'),
  analytics('Analytics'),
  social('Social'),
  profile('Profile'),
  schedule('Schedule');

  const AppTab(this.label);
  
  final String label;
}

@freezed
class NavigationState with _$NavigationState {
  const factory NavigationState({
    @Default(AppTab.home) AppTab currentTab,
    @Default(0) int currentIndex,
  }) = _NavigationState;
}