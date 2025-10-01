import '../entities/training_profile_entity.dart';

/// Service for managing training profile ordering logic and validation
class TrainingProfileOrderService {
  const TrainingProfileOrderService();

  /// Default profile IDs in their original order
  static const List<String> defaultOrder = ['playground', 'benchmarks', 'trainings', 'training'];

  /// Validates and sanitizes profile order list
  /// Ensures all default profiles are present and removes any unknown profiles
  List<String> validateAndSanitizeOrder(List<String>? savedOrder) {
    if (savedOrder == null || savedOrder.isEmpty) {
      return List.from(defaultOrder);
    }

    // Start with saved order
    final sanitizedOrder = <String>[];
    
    // Add saved profiles that exist in default profiles
    for (final profileId in savedOrder) {
      if (defaultOrder.contains(profileId) && !sanitizedOrder.contains(profileId)) {
        sanitizedOrder.add(profileId);
      }
    }

    // Add any missing default profiles at the end
    for (final defaultProfileId in defaultOrder) {
      if (!sanitizedOrder.contains(defaultProfileId)) {
        sanitizedOrder.add(defaultProfileId);
      }
    }

    return sanitizedOrder;
  }

  /// Reorders profiles based on new index positions
  /// Returns new ordered list of profile entities
  List<TrainingProfileEntity> reorderProfiles(
    List<TrainingProfileEntity> profiles,
    int oldIndex,
    int newIndex,
  ) {
    // Create mutable copy
    final reorderedProfiles = List<TrainingProfileEntity>.from(profiles);
    
    // Remove item from old position
    final item = reorderedProfiles.removeAt(oldIndex);
    
    // Insert at new position
    reorderedProfiles.insert(newIndex, item);
    
    // Update order indices
    final updatedProfiles = <TrainingProfileEntity>[];
    for (int i = 0; i < reorderedProfiles.length; i++) {
      updatedProfiles.add(reorderedProfiles[i].withOrder(i));
    }

    return updatedProfiles;
  }

  /// Converts profile entities to ordered ID list for persistence
  List<String> profilesToOrderedIds(List<TrainingProfileEntity> profiles) {
    // Sort by order index first, then extract IDs
    final sortedProfiles = List<TrainingProfileEntity>.from(profiles)
      ..sort((a, b) => a.order.compareTo(b.order));
    
    return sortedProfiles.map((profile) => profile.id).toList();
  }

  /// Converts ordered ID list to profile entities with proper ordering
  List<TrainingProfileEntity> orderedIdsToProfiles(List<String> orderedIds) {
    final allProfiles = TrainingProfileEntity.defaultProfiles;
    final orderedProfiles = <TrainingProfileEntity>[];

    // Create ordered list based on saved order
    for (int i = 0; i < orderedIds.length; i++) {
      final profileId = orderedIds[i];
      final defaultProfile = allProfiles.firstWhere(
        (profile) => profile.id == profileId,
        orElse: () => throw ArgumentError('Unknown profile ID: $profileId'),
      );
      
      // Create profile with updated order index
      orderedProfiles.add(defaultProfile.withOrder(i));
    }

    return orderedProfiles;
  }

  /// Validates that profile order contains exactly the expected profiles
  bool isValidProfileOrder(List<String> profileOrder) {
    if (profileOrder.length != defaultOrder.length) {
      return false;
    }

    for (final expectedId in defaultOrder) {
      if (!profileOrder.contains(expectedId)) {
        return false;
      }
    }

    // Check for duplicates
    return profileOrder.toSet().length == profileOrder.length;
  }
}