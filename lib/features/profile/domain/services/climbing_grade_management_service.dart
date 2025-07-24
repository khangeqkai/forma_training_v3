/// Domain service that handles business logic for climbing grade scale and grade management.
/// Extracts scale availability calculation, "I don't know" option insertion logic,
/// and grade update rules from the presentation layer to maintain clean architecture.
class ClimbingGradeManagementService {
  /// Processes available scales based on scale data and allowUnknown setting.
  /// Handles "I don't know" option insertion and ordering.
  List<String> processAvailableScales({
    required Map<String, List<String>> scaleData,
    required bool allowUnknown,
  }) {
    final scales = scaleData.keys.toList();

    if (allowUnknown) {
      // Add "I don't know" option first if not already present
      const unknownOption = "I don't know";
      if (!scales.contains(unknownOption)) {
        scales.insert(0, unknownOption);
      }
    }

    return scales;
  }

  /// Determines the optimal initial scale selection based on available scales and initial value.
  /// Implements business rules for scale initialization.
  String? determineInitialScale({
    required List<String> availableScales,
    String? requestedInitialScale,
  }) {
    // Use requested initial scale if it exists in available scales
    if (requestedInitialScale != null &&
        availableScales.contains(requestedInitialScale)) {
      return requestedInitialScale;
    }

    // Fallback to first available scale
    if (availableScales.isNotEmpty) {
      return availableScales.first;
    }

    return null;
  }

  /// Processes available grades based on selected scale and business rules.
  /// Handles "I don't know" option insertion and scale-specific grade availability.
  List<String> processAvailableGrades({
    required String? selectedScale,
    required Map<String, List<String>> scaleData,
    required bool allowUnknown,
  }) {
    // Handle "I don't know" scale or null scale
    if (selectedScale == null || selectedScale == "I don't know") {
      return allowUnknown ? ["I don't know"] : [];
    }

    // Get grades for the selected scale
    final grades = List<String>.from(scaleData[selectedScale] ?? []);

    if (allowUnknown) {
      // Add "I don't know" option first if not already present
      const unknownOption = "I don't know";
      if (!grades.contains(unknownOption)) {
        grades.insert(0, unknownOption);
      }
    }

    return grades;
  }

  /// Determines the optimal initial grade selection based on available grades and initial value.
  /// Implements business rules for grade initialization and validation.
  String? determineInitialGrade({
    required List<String> availableGrades,
    String? requestedInitialGrade,
  }) {
    // Use requested initial grade if it exists in available grades
    if (requestedInitialGrade != null &&
        availableGrades.contains(requestedInitialGrade)) {
      return requestedInitialGrade;
    }

    // Fallback to first available grade
    if (availableGrades.isNotEmpty) {
      return availableGrades.first;
    }

    return null;
  }

  /// Validates and adjusts selected grade when available grades change.
  /// Implements business rules for maintaining valid grade selection.
  String? validateAndAdjustGrade({
    required String? currentGrade,
    required List<String> availableGrades,
  }) {
    // If current grade is valid in new available grades, keep it
    if (currentGrade != null && availableGrades.contains(currentGrade)) {
      return currentGrade;
    }

    // Otherwise, select first available grade or null if none available
    return availableGrades.isNotEmpty ? availableGrades.first : null;
  }

  /// Handles scale change business logic including grade reset and validation.
  /// Returns updated grade selection based on new scale.
  ClimbingGradeUpdateResult handleScaleChange({
    required String newScale,
    required Map<String, List<String>> scaleData,
    required bool allowUnknown,
  }) {
    // Process new available grades for the selected scale
    final newAvailableGrades = processAvailableGrades(
      selectedScale: newScale,
      scaleData: scaleData,
      allowUnknown: allowUnknown,
    );

    // Determine new grade selection (reset to first available)
    final newSelectedGrade = determineInitialGrade(
      availableGrades: newAvailableGrades,
      requestedInitialGrade: null, // Reset grade when scale changes
    );

    return ClimbingGradeUpdateResult(
      selectedScale: newScale,
      selectedGrade: newSelectedGrade,
      availableGrades: newAvailableGrades,
    );
  }

  /// Initializes complete climbing grade state including scales and grades.
  /// Implements all initialization business rules in one operation.
  ClimbingGradeInitializationResult initializeClimbingGradeState({
    required Map<String, List<String>> scaleData,
    required bool allowUnknown,
    String? requestedInitialScale,
    String? requestedInitialGrade,
  }) {
    // Process available scales
    final availableScales = processAvailableScales(
      scaleData: scaleData,
      allowUnknown: allowUnknown,
    );

    // Determine initial scale
    final selectedScale = determineInitialScale(
      availableScales: availableScales,
      requestedInitialScale: requestedInitialScale,
    );

    // Process available grades for the selected scale
    final availableGrades = processAvailableGrades(
      selectedScale: selectedScale,
      scaleData: scaleData,
      allowUnknown: allowUnknown,
    );

    // Determine initial grade
    final selectedGrade = determineInitialGrade(
      availableGrades: availableGrades,
      requestedInitialGrade: requestedInitialGrade,
    );

    return ClimbingGradeInitializationResult(
      availableScales: availableScales,
      selectedScale: selectedScale,
      availableGrades: availableGrades,
      selectedGrade: selectedGrade,
    );
  }
}

/// Result data class for scale change operations
class ClimbingGradeUpdateResult {
  final String selectedScale;
  final String? selectedGrade;
  final List<String> availableGrades;

  const ClimbingGradeUpdateResult({
    required this.selectedScale,
    required this.selectedGrade,
    required this.availableGrades,
  });
}

/// Result data class for complete initialization operations
class ClimbingGradeInitializationResult {
  final List<String> availableScales;
  final String? selectedScale;
  final List<String> availableGrades;
  final String? selectedGrade;

  const ClimbingGradeInitializationResult({
    required this.availableScales,
    required this.selectedScale,
    required this.availableGrades,
    required this.selectedGrade,
  });
}