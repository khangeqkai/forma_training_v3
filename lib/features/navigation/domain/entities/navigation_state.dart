import 'package:freezed_annotation/freezed_annotation.dart';

part 'navigation_state.freezed.dart';

enum AppTab {
  home('Home'),
  history('History'),
  train('Train'),
  schedule('Schedule'),
  social('Social');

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