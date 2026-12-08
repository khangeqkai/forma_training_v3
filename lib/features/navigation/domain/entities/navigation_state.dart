import 'package:freezed_annotation/freezed_annotation.dart';

part 'navigation_state.freezed.dart';

enum AppTab {
  home('Home'),
  train('Train'),
  analytics('Analytics'),

  /// Reached from the avatar on the Home header; no bar item represents it.
  profile('Profile');

  const AppTab(this.label);

  final String label;
}

@freezed
class NavigationState with _$NavigationState {
  const factory NavigationState({
    @Default(AppTab.home) AppTab currentTab,
  }) = _NavigationState;
}
