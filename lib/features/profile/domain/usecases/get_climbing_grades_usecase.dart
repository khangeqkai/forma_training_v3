import '../entities/climbing_grade_entity.dart';
import '../repositories/climbing_grade_repository.dart';

/// Use case for loading climbing grades
/// Coordinates between presentation layer and climbing grade repository
class GetClimbingGradesUseCase {
  final ClimbingGradeRepository repository;

  GetClimbingGradesUseCase(this.repository);

  /// Loads all climbing grades organized by type and scale
  Future<Map<ClimbingType, Map<String, List<String>>>> call() async {
    return await repository.loadClimbingGrades();
  }

  /// Gets available scales for a specific climbing type
  List<String> getScalesForType(
    Map<ClimbingType, Map<String, List<String>>> grades,
    ClimbingType type, {
    bool allowUnknown = true,
  }) {
    return repository.getScalesForType(grades, type,
        allowUnknown: allowUnknown);
  }

  /// Gets available grades for a specific type and scale
  List<String> getGradesForScale(
    Map<ClimbingType, Map<String, List<String>>> grades,
    ClimbingType type,
    String scale, {
    bool allowUnknown = true,
  }) {
    return repository.getGradesForScale(grades, type, scale,
        allowUnknown: allowUnknown);
  }
}
