import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/endurance_profile_entity.dart';

part 'endurance_profile_model.freezed.dart';
part 'endurance_profile_model.g.dart';

@freezed
class EnduranceProfileModel with _$EnduranceProfileModel {
  const factory EnduranceProfileModel({
    required String id,
    required String userId,
    required String name,
    required int maxPowerPercentage,
    required int workDurationSeconds,
    required int restDurationSeconds,
    required int reps,
    required int sets,
    @Default(300) int restBetweenSetsSeconds,
    @Default('both') String targetHands,
    @Default('percentMaxPull') String powerMode,
    @Default(20) int manualPowerKg,
    @Default(false) bool isDefault,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _EnduranceProfileModel;

  factory EnduranceProfileModel.fromJson(Map<String, dynamic> json) =>
      _$EnduranceProfileModelFromJson(json);
}

extension EnduranceProfileModelX on EnduranceProfileModel {
  EnduranceProfileEntity toEntity() {
    return EnduranceProfileEntity(
      id: id,
      name: name,
      maxPowerPercentage: maxPowerPercentage,
      workDurationSeconds: workDurationSeconds,
      restDurationSeconds: restDurationSeconds,
      reps: reps,
      sets: sets,
      restBetweenSetsSeconds: restBetweenSetsSeconds,
      targetHands: _stringToTargetHands(targetHands),
      powerMode: _stringToPowerMode(powerMode),
      manualPowerKg: manualPowerKg,
      isDefault: isDefault,
    );
  }

  static EnduranceProfileModel fromEntity(EnduranceProfileEntity entity, String userId) {
    return EnduranceProfileModel(
      id: entity.id,
      userId: userId,
      name: entity.name,
      maxPowerPercentage: entity.maxPowerPercentage,
      workDurationSeconds: entity.workDurationSeconds,
      restDurationSeconds: entity.restDurationSeconds,
      reps: entity.reps,
      sets: entity.sets,
      restBetweenSetsSeconds: entity.restBetweenSetsSeconds,
      targetHands: _targetHandsToString(entity.targetHands),
      powerMode: _powerModeToString(entity.powerMode),
      manualPowerKg: entity.manualPowerKg,
      isDefault: entity.isDefault,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  static TargetHands _stringToTargetHands(String value) {
    switch (value) {
      case 'left':
        return TargetHands.left;
      case 'right':
        return TargetHands.right;
      case 'both':
      default:
        return TargetHands.both;
    }
  }

  static String _targetHandsToString(TargetHands targetHands) {
    switch (targetHands) {
      case TargetHands.left:
        return 'left';
      case TargetHands.right:
        return 'right';
      case TargetHands.both:
        return 'both';
    }
  }

  static PowerMode _stringToPowerMode(String value) {
    switch (value) {
      case 'percentMaxPull':
        return PowerMode.percentMaxPull;
      case 'percentAverageMaxPull':
        return PowerMode.percentAverageMaxPull;
      case 'percentTodaysMaxPull':
        return PowerMode.percentTodaysMaxPull;
      case 'manual':
        return PowerMode.manual;
      default:
        return PowerMode.percentMaxPull;
    }
  }

  static String _powerModeToString(PowerMode powerMode) {
    switch (powerMode) {
      case PowerMode.percentMaxPull:
        return 'percentMaxPull';
      case PowerMode.percentAverageMaxPull:
        return 'percentAverageMaxPull';
      case PowerMode.percentTodaysMaxPull:
        return 'percentTodaysMaxPull';
      case PowerMode.manual:
        return 'manual';
    }
  }
}