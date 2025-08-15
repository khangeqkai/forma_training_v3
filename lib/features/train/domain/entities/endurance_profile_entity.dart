import 'package:freezed_annotation/freezed_annotation.dart';

part 'endurance_profile_entity.freezed.dart';
part 'endurance_profile_entity.g.dart';

enum TargetHands {
  left,
  right,
  both;

  String get displayName {
    switch (this) {
      case TargetHands.left:
        return 'Left';
      case TargetHands.right:
        return 'Right';
      case TargetHands.both:
        return 'Both';
    }
  }
}

@freezed
class EnduranceProfileEntity with _$EnduranceProfileEntity {
  const factory EnduranceProfileEntity({
    required String id,
    required String name,
    required int maxPowerPercentage,
    required int workDurationSeconds,
    required int restDurationSeconds,
    required int reps,
    required int sets,
    @Default(TargetHands.both) TargetHands targetHands,
    @Default(true) bool isDefault,
  }) = _EnduranceProfileEntity;

  factory EnduranceProfileEntity.fromJson(Map<String, dynamic> json) =>
      _$EnduranceProfileEntityFromJson(json);

  static EnduranceProfileEntity get defaultProfile => const EnduranceProfileEntity(
    id: 'default',
    name: 'Default Profile',
    maxPowerPercentage: 40,
    workDurationSeconds: 40,
    restDurationSeconds: 20,
    reps: 12,
    sets: 3,
    targetHands: TargetHands.both,
    isDefault: true,
  );
}