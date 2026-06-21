import '../../domain/entities/climbing_grade_entity.dart';
import 'climbing_grade_data.dart';

/// Data source for climbing grade data.
///
/// Grades are static reference data baked into the app (see
/// [kClimbingGrades]) — there is no asset to load or parse, so there is no
/// failure mode to fall back from.
abstract class ClimbingGradeDataSource {
  Future<Map<ClimbingType, Map<String, List<String>>>> loadClimbingGrades();
}

class ClimbingGradeDataSourceImpl implements ClimbingGradeDataSource {
  @override
  Future<Map<ClimbingType, Map<String, List<String>>>>
      loadClimbingGrades() async {
    return kClimbingGrades;
  }
}
