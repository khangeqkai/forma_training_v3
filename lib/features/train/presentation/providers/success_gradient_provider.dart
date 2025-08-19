import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'success_gradient_provider.g.dart';

/// Provider that tracks whether the success gradient should be shown
/// Used to change the app background when showing DOWN state
@riverpod
class SuccessGradientNotifier extends _$SuccessGradientNotifier {
  @override
  bool build() => false;

  /// Show the success gradient (green colors)
  void showSuccessGradient() {
    state = true;
  }

  /// Hide the success gradient (return to normal colors)
  void hideSuccessGradient() {
    state = false;
  }
}