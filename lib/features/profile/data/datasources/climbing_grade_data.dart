import '../../domain/entities/climbing_grade_entity.dart';

/// Climbing grade scales and their ordered grades.
///
/// Static reference data baked into the app: climbing-grade standards
/// (V-scale, Fontainebleau, YDS, French, Ewbank) are fixed and never change at
/// runtime, so there is no asset load or parse step that could fail.
///
/// NOTE: "I don't know" is a UI-only option injected by
/// `ClimbingGradeManagementService` (and filtered back out for downstream
/// calculations). It is intentionally NOT part of this data.
///
/// This is a top-level `final` rather than `const` because `ClimbingType` is a
/// Freezed union that overrides `==`, which Dart disallows as a const map key.
final Map<ClimbingType, Map<String, List<String>>> kClimbingGrades = {
  const ClimbingType.bouldering(): {
    'V-scale': [
      'VB', 'V0', 'V1', 'V2', 'V3', 'V4', 'V5', 'V6', 'V7', 'V8', 'V9', 'V10',
      'V11', 'V12', 'V13', 'V14', 'V15', 'V16', 'V17',
    ],
    'Fontainebleau (Font)': [
      '3', '4', '5', '5+', '6A', '6B', '6C', '7A', '7A+', '7B', '7B+', '7C',
      '8A', '8A+', '8B', '8B+', '8C', '8C+', '9A',
    ],
  },
  const ClimbingType.sportClimbing(): {
    'YDS (USA)': [
      '5.6', '5.7', '5.8', '5.9', '5.10a', '5.10b', '5.10c', '5.10d', '5.11a',
      '5.11b', '5.11c', '5.11d', '5.12a', '5.12b', '5.12c', '5.12d', '5.13a',
      '5.13b', '5.13c', '5.13d', '5.14a', '5.14b', '5.14c', '5.14d', '5.15a',
      '5.15b', '5.15c', '5.15d',
    ],
    'French (Sport)': [
      '4', '4+', '5a', '5b', '5c', '6a', '6a+', '6b', '6b+', '6c', '6c+', '7a',
      '7a+', '7b', '7b+', '7c', '7c+', '8a', '8a+', '8b', '8b+', '8c', '8c+',
      '9a', '9a+', '9b', '9b+', '9c',
    ],
    'Ewbank (AUS/NZ)': [
      '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23',
      '24', '25', '26', '27', '28', '29', '30', '31', '32', '33', '34', '35',
      '36', '37', '38', '39',
    ],
  },
};
