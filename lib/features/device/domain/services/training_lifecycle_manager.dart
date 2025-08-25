import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';

/// Service for managing training lifecycle callbacks
class TrainingLifecycleManager {
  /// Initialize lifecycle callbacks when training starts
  static void initializeLifecycleCallbacks({
    required Ref ref,
    required Future<void> Function(String deviceId, {String trainingType}) onResumeTraining,
    required Future<void> Function({bool force}) onPauseTraining,
    required Future<void> Function(String deviceId, String trainingType) onDeviceSleptWhileInBackground,
  }) {
    final lifecycleManager = ref.read(appLifecycleManagerProvider);
    lifecycleManager.setCallbacks(
      onResumeTraining: (deviceId) async => await onResumeTraining(deviceId),
      onPauseTraining: () async => await onPauseTraining(),
      onDeviceSleptWhileInBackground: onDeviceSleptWhileInBackground,
    );
  }

  /// Handle device sleep scenario during background app usage
  static Future<void> handleDeviceSleptWhileInBackground({
    required String deviceId,
    required String trainingType,
    required VoidCallback onNavigateToAdd,
  }) async {
    debugPrint('💤 [TrainingLifecycle] Device went to sleep while app was in background');
    debugPrint('  - Device ID: $deviceId');
    debugPrint('  - Training type: $trainingType');
    
    try {
      // Navigate back to add page
      onNavigateToAdd();
      
      debugPrint('💤 [TrainingLifecycle] Successfully handled device sleep scenario');
    } catch (e) {
      debugPrint('❌ [TrainingLifecycle] Error handling device sleep: $e');
    }
  }
}