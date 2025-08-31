import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';

/// Service for managing training lifecycle callbacks
class TrainingLifecycleManager {
  /// Initialize lifecycle callbacks when training starts
  static void initializeLifecycleCallbacks({
    required Ref ref,
    required Future<void> Function() onStopTraining,
  }) {
    final lifecycleManager = ref.read(appLifecycleManagerProvider);
    lifecycleManager.setCallbacks(
      onStopTraining: onStopTraining,
    );
  }
}