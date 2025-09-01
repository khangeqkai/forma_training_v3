import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_rating_entity.freezed.dart';

@freezed
class SessionRating with _$SessionRating {
  const factory SessionRating.veryEasy() = _VeryEasy;
  const factory SessionRating.easy() = _Easy;
  const factory SessionRating.moderate() = _Moderate;
  const factory SessionRating.hard() = _Hard;
  const factory SessionRating.veryHard() = _VeryHard;

  const SessionRating._();

  String get displayName {
    return when(
      veryEasy: () => 'Very Easy',
      easy: () => 'Easy',
      moderate: () => 'Moderate',
      hard: () => 'Hard',
      veryHard: () => 'Very Hard',
    );
  }

  String get value {
    return when(
      veryEasy: () => 'very_easy',
      easy: () => 'easy',
      moderate: () => 'moderate',
      hard: () => 'hard',
      veryHard: () => 'very_hard',
    );
  }

  String get description {
    return when(
      veryEasy: () => 'Very Easy',
      easy: () => 'Easy',
      moderate: () => 'Moderate',
      hard: () => 'Hard',
      veryHard: () => 'Very Hard',
    );
  }

  static List<SessionRating> get allRatings => [
        const SessionRating.veryEasy(),
        const SessionRating.easy(),
        const SessionRating.moderate(),
        const SessionRating.hard(),
        const SessionRating.veryHard(),
      ];
}