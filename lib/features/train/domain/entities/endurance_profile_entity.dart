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

enum PowerMode {
  percentMaxPull,
  percentAverageMaxPull,
  percentTodaysMaxPull,
  manual;

  String get displayName {
    switch (this) {
      case PowerMode.percentMaxPull:
        return '% Max Pull';
      case PowerMode.percentAverageMaxPull:
        return '% Average Max Pull';
      case PowerMode.percentTodaysMaxPull:
        return '% Today\'s Max Pull';
      case PowerMode.manual:
        return 'Manual';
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
    @Default(300) int restBetweenSetsSeconds, // Default 5 minutes
    @Default(TargetHands.both) TargetHands targetHands,
    @Default(PowerMode.percentMaxPull) PowerMode powerMode,
    @Default(20) int manualPowerKg,
    @Default(true) bool isDefault,
  }) = _EnduranceProfileEntity;

  factory EnduranceProfileEntity.fromJson(Map<String, dynamic> json) =>
      _$EnduranceProfileEntityFromJson(json);

  static EnduranceProfileEntity get defaultProfile => const EnduranceProfileEntity(
    id: 'default',
    name: 'Endurance (Aerobic Capacity) — Intervals',
    maxPowerPercentage: 40,
    workDurationSeconds: 40,
    restDurationSeconds: 20,
    reps: 12,
    sets: 2,
    restBetweenSetsSeconds: 300, // 5 minutes
    targetHands: TargetHands.both,
    powerMode: PowerMode.percentMaxPull,
    manualPowerKg: 20,
    isDefault: true,
  );
}