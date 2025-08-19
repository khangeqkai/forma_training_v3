import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rest_gradient_provider.g.dart';

/// Provider that tracks whether the rest gradient should be shown
/// Used to change the app background when showing rest between sets
@riverpod
class RestGradientNotifier extends _$RestGradientNotifier {
  @override
  bool build() => false;

  /// Show the rest gradient (blue colors)
  void showRestGradient() {
    state = true;
  }

  /// Hide the rest gradient (return to normal colors)
  void hideRestGradient() {
    state = false;
  }
}