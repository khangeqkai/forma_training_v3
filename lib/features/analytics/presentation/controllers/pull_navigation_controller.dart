import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pull_navigation_controller.g.dart';

/// Controller to manage navigation between individual pulls
@Riverpod(keepAlive: true)
class PullNavigationController extends _$PullNavigationController {
  @override
  int build() {
    // Start at first pull (index 0)
    return 0;
  }

  /// Navigate to next pull
  void nextPull(int totalPulls) {
    if (totalPulls == 0) return;
    state = (state + 1) % totalPulls; // Wrap around to first pull
  }

  /// Navigate to previous pull
  void previousPull(int totalPulls) {
    if (totalPulls == 0) return;
    state = (state - 1 + totalPulls) % totalPulls; // Wrap around to last pull
  }

  /// Jump to a specific pull index
  void goToPull(int index, int totalPulls) {
    if (totalPulls == 0) return;
    if (index >= 0 && index < totalPulls) {
      state = index;
    }
  }

  /// Reset to first pull
  void reset() {
    state = 0;
  }

  /// Get current pull number (1-based for display)
  int get currentPullNumber => state + 1;
}
