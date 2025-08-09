import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/entities/training_display_config_entity.dart';
import '../../domain/usecases/determine_training_display_state_usecase.dart';
import '../../domain/services/training_display_calculation_service.dart';

/// Presentation layer service for managing training display logic
class TrainingDisplayService {
  final DetermineTrainingDisplayStateUseCase _determineStateUseCase;
  final TrainingDisplayCalculationService _calculationService;
  
  TrainingDisplayService(
    this._determineStateUseCase,
    this._calculationService,
  );
  
  /// Get the current display entity based on training conditions
  TrainingDisplayEntity getCurrentDisplayEntity({
    required TrainingDisplayConfigEntity config,
    double? currentValue,
    double? maxValue,
    int? timeRemaining,
    bool hasReachedThreshold = false,
    TrainingDisplayState? forceState,
  }) {
    return _determineStateUseCase.call(
      config: config,
      currentValue: currentValue,
      maxValue: maxValue,
      timeRemaining: timeRemaining,
      hasReachedThreshold: hasReachedThreshold,
      forceState: forceState,
    );
  }
  
  /// Get calculation service for UI positioning
  TrainingDisplayCalculationService get calculationService => _calculationService;
}

/// Provider for TrainingDisplayService
final trainingDisplayServiceProvider = Provider<TrainingDisplayService>((ref) {
  return TrainingDisplayService(
    DetermineTrainingDisplayStateUseCase(),
    TrainingDisplayCalculationService(),
  );
});

/// Provider for TrainingDisplayConfigEntity based on training mode
final trainingDisplayConfigProvider = Provider.family<TrainingDisplayConfigEntity, String>(
  (ref, trainingMode) {
    return switch (trainingMode) {
      'max_pull' => TrainingDisplayConfigEntity.maxPull(),
      'playground' => TrainingDisplayConfigEntity.playground(),
      'endurance' => TrainingDisplayConfigEntity.endurance(),
      _ => TrainingDisplayConfigEntity.playground(), // Default fallback
    };
  },
);