import '../entities/endurance_profile_entity.dart';

/// Service for managing endurance profile ordering logic and validation
class EnduranceProfileOrderService {
  const EnduranceProfileOrderService();

  /// Default profile IDs in their original order
  static const List<String> defaultOrder = ['default', 'max_strength', 'power_endurance'];

  /// Validates and sanitizes profile order list
  /// Ensures all default profiles are present and custom profiles maintain their positions
  List<String> validateAndSanitizeOrder(List<String>? savedOrder, List<EnduranceProfileEntity> allProfiles) {
    if (savedOrder == null || savedOrder.isEmpty) {
      // Return order based on current profiles
      final customProfiles = allProfiles.where((p) => !defaultOrder.contains(p.id)).map((p) => p.id).toList();
      return [...defaultOrder, ...customProfiles];
    }

    final sanitizedOrder = <String>[];
    final allProfileIds = allProfiles.map((p) => p.id).toSet();
    
    // Add saved profiles that still exist in current profiles
    for (final profileId in savedOrder) {
      if (allProfileIds.contains(profileId) && !sanitizedOrder.contains(profileId)) {
        sanitizedOrder.add(profileId);
      }
    }

    // Add any missing profiles (both default and custom) at the end
    for (final profile in allProfiles) {
      if (!sanitizedOrder.contains(profile.id)) {
        sanitizedOrder.add(profile.id);
      }
    }

    return sanitizedOrder;
  }

  /// Reorders profiles based on new index positions
  /// Returns new ordered list of profile entities
  List<EnduranceProfileEntity> reorderProfiles(
    List<EnduranceProfileEntity> profiles,
    int oldIndex,
    int newIndex,
  ) {
    // Calculate adjusted new index for ReorderableList convention  
    final adjustedNewIndex = newIndex > oldIndex ? newIndex - 1 : newIndex;

    // Create mutable copy
    final reorderedProfiles = List<EnduranceProfileEntity>.from(profiles);
    
    // Remove item from old position
    final item = reorderedProfiles.removeAt(oldIndex);
    
    // Insert at new position
    reorderedProfiles.insert(adjustedNewIndex, item);
    
    // Update order indices
    final updatedProfiles = <EnduranceProfileEntity>[];
    for (int i = 0; i < reorderedProfiles.length; i++) {
      updatedProfiles.add(reorderedProfiles[i].copyWith(order: i));
    }

    return updatedProfiles;
  }

  /// Converts profile entities to ordered ID list for persistence
  List<String> profilesToOrderedIds(List<EnduranceProfileEntity> profiles) {
    // Sort by order index first, then extract IDs
    final sortedProfiles = List<EnduranceProfileEntity>.from(profiles)
      ..sort((a, b) => a.order.compareTo(b.order));
    
    return sortedProfiles.map((profile) => profile.id).toList();
  }

  /// Applies saved order to profile entities
  List<EnduranceProfileEntity> applyOrderToProfiles(
    List<EnduranceProfileEntity> profiles, 
    List<String> orderedIds
  ) {
    final profilesById = {for (var profile in profiles) profile.id: profile};
    final orderedProfiles = <EnduranceProfileEntity>[];

    // Create ordered list based on saved order
    for (int i = 0; i < orderedIds.length; i++) {
      final profileId = orderedIds[i];
      final profile = profilesById[profileId];
      
      if (profile != null) {
        // Create profile with updated order index
        orderedProfiles.add(profile.copyWith(order: i));
      }
    }

    return orderedProfiles;
  }

  /// Validates that profile order contains valid profiles
  bool isValidProfileOrder(List<String> profileOrder, List<EnduranceProfileEntity> allProfiles) {
    final allProfileIds = allProfiles.map((p) => p.id).toSet();
    
    // Check that all IDs in profileOrder exist in current profiles
    for (final profileId in profileOrder) {
      if (!allProfileIds.contains(profileId)) {
        return false;
      }
    }

    // Check for duplicates
    return profileOrder.toSet().length == profileOrder.length;
  }
}