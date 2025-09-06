import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'endurance_widget_state_provider.g.dart';

/// Notifier for managing endurance widget state capture and restoration
@riverpod
class EnduranceWidgetStateBridge extends _$EnduranceWidgetStateBridge {
  @override
  Map<String, dynamic> build() {
    return <String, dynamic>{};
  }

  /// Capture widget state from the EnduranceTrainingDisplayWidget
  void captureWidgetState(Map<String, dynamic> widgetState) {
    state = widgetState;
  }

  /// Get captured widget state for restoration
  Map<String, dynamic> getCapturedState() {
    return state;
  }

  /// Clear captured state
  void clearState() {
    state = <String, dynamic>{};
  }
}