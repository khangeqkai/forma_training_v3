import '../entities/climbing_grade_entity.dart';

/// Repository interface for climbing grade data access
/// Defines the contract for loading climbing grade scales and grades
abstract class ClimbingGradeRepository {
  /// Loads all climbing grades organized by type and scale
  /// Returns a map where keys are ClimbingType and values are maps of scale names to grade lists
  Future<Map<ClimbingType, Map<String, List<String>>>> loadClimbingGrades();
  
  /// Gets available scales for a specific climbing type
  /// [allowUnknown] determines if "I don't know" options are included
  List<String> getScalesForType(
    Map<ClimbingType, Map<String, List<String>>> grades,
    ClimbingType type, {
    bool allowUnknown = true,
  });
  
  /// Gets available grades for a specific type and scale
  /// [allowUnknown] determines if "I don't know" options are included
  List<String> getGradesForScale(
    Map<ClimbingType, Map<String, List<String>>> grades,
    ClimbingType type,
    String scale, {
    bool allowUnknown = true,
  });
}