import 'package:freezed_annotation/freezed_annotation.dart';

part 'endurance_profile_entity.freezed.dart';
part 'endurance_profile_entity.g.dart';

@freezed
class SetConfig with _$SetConfig {
  const factory SetConfig({
    required int reps,
    required int power,
  }) = _SetConfig;

  factory SetConfig.fromJson(Map<String, dynamic> json) =>
      _$SetConfigFromJson(json);
}

enum TargetHands {
  left,
  both,
  right;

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
  const EnduranceProfileEntity._(); // Private constructor for getters

  const factory EnduranceProfileEntity({
    required String id,
    required String userId,
    required String name,
    required int workDurationSeconds,
    required int restDurationSeconds,
    required List<SetConfig> setsConfig, // New single source of truth
    @Default(300) int restBetweenSetsSeconds, // Default 5 minutes
    @Default(TargetHands.both) TargetHands targetHands,
    @Default(PowerMode.percentMaxPull) PowerMode powerMode,
    String? iconName,
    @Default(true) bool isDefault,
    // Device selection for target calculations
    String? preferredDeviceId,
    // Grace period for being out of target zone before marking rep as failed
    @Default(3) int outOfZoneGracePeriodSeconds,
  }) = _EnduranceProfileEntity;

  // Computed properties for convenience
  int get sets => setsConfig.length;
  List<int> get repsPerSet => setsConfig.map((config) => config.reps).toList();
  List<int> get powerPercentagePerSet => setsConfig.map((config) => config.power).toList();

  factory EnduranceProfileEntity.fromJson(Map<String, dynamic> json) =>
      _$EnduranceProfileEntityFromJson(json);

  static EnduranceProfileEntity get defaultProfile => const EnduranceProfileEntity(
    id: 'default',
    userId: '',
    name: 'Endurance (Aerobic Capacity) — Intervals',
    workDurationSeconds: 20,
    restDurationSeconds: 20,
    setsConfig: [
      SetConfig(reps: 12, power: 40),
      SetConfig(reps: 12, power: 40),
    ],
    restBetweenSetsSeconds: 300, // 5 minutes
    targetHands: TargetHands.both,
    powerMode: PowerMode.percentMaxPull,
    iconName: null, // No default icon
    isDefault: true,
    outOfZoneGracePeriodSeconds: 3, // 3 seconds grace period
  );
}