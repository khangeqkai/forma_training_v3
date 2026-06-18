import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/services/sustainable_force_calculator_service.dart';

part 'analysis_window_controller.g.dart';

/// Controller to manage the selected analysis window duration
/// Special value -1.0 indicates "Auto" mode (adaptive window)
@Riverpod(keepAlive: true)
class AnalysisWindowController extends _$AnalysisWindowController {
  /// Special value to indicate adaptive/auto window mode
  static const double autoWindow = -1.0;

  @override
  double build() {
    // Start with default 1.0 second window
    return SustainableForceCalculatorService.defaultWindow;
  }

  /// Set the analysis window duration
  void setWindow(double windowDurationMs) {
    state = windowDurationMs;
  }

  /// Set to adaptive/auto window mode
  void setAutoWindow() {
    state = autoWindow;
  }

  /// Check if currently in auto window mode
  bool get isAutoMode => state == autoWindow;

  /// Get formatted window label for display (e.g., "1.0s" or "Auto")
  String get windowLabel {
    if (isAutoMode) {
      return 'Auto';
    }
    final seconds = state / 1000.0;
    return '${seconds.toStringAsFixed(1)}s';
  }

  /// Get all available window options (including auto)
  List<double> get availableWindows {
    return [autoWindow, ...SustainableForceCalculatorService.availableWindows];
  }

  /// Get label for a specific window value
  String getLabelForWindow(double windowMs) {
    if (windowMs == autoWindow) {
      return 'Auto';
    }
    final seconds = windowMs / 1000.0;
    return '${seconds.toStringAsFixed(1)}s';
  }
}
