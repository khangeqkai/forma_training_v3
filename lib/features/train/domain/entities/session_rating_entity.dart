import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_rating_entity.freezed.dart';

@freezed
class SessionRating with _$SessionRating {
  const factory SessionRating.feltGreat() = _FeltGreat;
  const factory SessionRating.feltOkay() = _FeltOkay;
  const factory SessionRating.feltTough() = _FeltTough;
  const factory SessionRating.feltOff() = _FeltOff;

  const SessionRating._();

  String get displayName {
    return when(
      feltGreat: () => '😄 Felt great',
      feltOkay: () => '🙂 Felt okay',
      feltTough: () => '😕 Felt tough',
      feltOff: () => '😞 Felt off',
    );
  }

  String get value {
    return when(
      feltGreat: () => 'felt_great',
      feltOkay: () => 'felt_okay',
      feltTough: () => 'felt_tough',
      feltOff: () => 'felt_off',
    );
  }

  String get emoji {
    return when(
      feltGreat: () => '😄',
      feltOkay: () => '🙂',
      feltTough: () => '😕',
      feltOff: () => '😞',
    );
  }

  String get description {
    return when(
      feltGreat: () => 'Felt great',
      feltOkay: () => 'Felt okay',
      feltTough: () => 'Felt tough',
      feltOff: () => 'Felt off',
    );
  }

  static List<SessionRating> get allRatings => [
        const SessionRating.feltGreat(),
        const SessionRating.feltOkay(),
        const SessionRating.feltTough(),
        const SessionRating.feltOff(),
      ];
}