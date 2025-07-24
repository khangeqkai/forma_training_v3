import '../../domain/entities/climbing_grade_entity.dart';
import '../../domain/repositories/climbing_grade_repository.dart';
import '../datasources/climbing_grade_datasource.dart';

/// Implementation of climbing grade repository
/// Coordinates between domain needs and data source
class ClimbingGradeRepositoryImpl implements ClimbingGradeRepository {
  final ClimbingGradeDataSource dataSource;

  ClimbingGradeRepositoryImpl({
    required this.dataSource,
  });

  @override
  Future<Map<ClimbingType, Map<String, List<String>>>>
      loadClimbingGrades() async {
    return await dataSource.loadClimbingGrades();
  }

  @override
  List<String> getScalesForType(
    Map<ClimbingType, Map<String, List<String>>> grades,
    ClimbingType type, {
    bool allowUnknown = true,
  }) {
    final scales = grades[type]?.keys.toList() ?? [];
    if (!allowUnknown) {
      return scales.where((scale) => scale != "I don't know").toList();
    }
    return scales;
  }

  @override
  List<String> getGradesForScale(
    Map<ClimbingType, Map<String, List<String>>> grades,
    ClimbingType type,
    String scale, {
    bool allowUnknown = true,
  }) {
    final gradeList = grades[type]?[scale] ?? [];
    if (!allowUnknown) {
      return gradeList.where((grade) => grade != "I don't know").toList();
    }
    return gradeList;
  }
}
