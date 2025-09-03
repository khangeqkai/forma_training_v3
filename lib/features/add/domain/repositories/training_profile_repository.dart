import '../entities/training_profile_entity.dart';

/// Repository interface for training profile management
abstract class TrainingProfileRepository {
  /// Gets the ordered list of training profiles
  /// Returns default order if no custom order is saved
  Future<List<TrainingProfileEntity>> getTrainingProfiles();

  /// Saves the new training profile order
  /// Returns true if save was successful, false otherwise
  Future<bool> saveTrainingProfileOrder(List<TrainingProfileEntity> profiles);

  /// Resets training profile order to default
  /// Returns true if reset was successful, false otherwise
  Future<bool> resetToDefaultOrder();

  /// Checks if user has customized the training profile order
  Future<bool> hasCustomOrder();
}