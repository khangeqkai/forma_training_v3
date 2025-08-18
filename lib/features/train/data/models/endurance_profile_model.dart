import 'dart:convert';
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
    required int workDurationSeconds,
    required int restDurationSeconds,
    required String setsConfigJson,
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
    final parsedSetsConfig = _jsonToSetsConfig(setsConfigJson);
    print('DEBUG: toEntity() - setsConfigJson: "$setsConfigJson"');
    print('DEBUG: toEntity() - parsed setsConfig: $parsedSetsConfig');
    
    final entity = EnduranceProfileEntity(
      id: id,
      name: name,
      workDurationSeconds: workDurationSeconds,
      restDurationSeconds: restDurationSeconds,
      setsConfig: parsedSetsConfig,
      restBetweenSetsSeconds: restBetweenSetsSeconds,
      targetHands: _stringToTargetHands(targetHands),
      powerMode: _stringToPowerMode(powerMode),
      manualPowerKg: manualPowerKg,
      isDefault: isDefault,
    );
    
    print('DEBUG: toEntity() - final entity sets: ${entity.sets}');
    return entity;
  }

  static EnduranceProfileModel fromEntity(EnduranceProfileEntity entity, String userId) {
    return EnduranceProfileModel(
      id: entity.id,
      userId: userId,
      name: entity.name,
      workDurationSeconds: entity.workDurationSeconds,
      restDurationSeconds: entity.restDurationSeconds,
      setsConfigJson: _setsConfigToJson(entity.setsConfig),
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

  static List<SetConfig> _jsonToSetsConfig(String json) {
    print('DEBUG: _jsonToSetsConfig called with: "$json"');
    try {
      // Handle empty or null JSON
      if (json.isEmpty || json == '[]') {
        print('DEBUG: JSON is empty, returning default sets config');
        return [const SetConfig(reps: 12, power: 40), const SetConfig(reps: 12, power: 40)];
      }
      final List<dynamic> decoded = jsonDecode(json);
      final result = decoded.map((item) => SetConfig.fromJson(item as Map<String, dynamic>)).toList();
      print('DEBUG: Successfully parsed sets config JSON to: $result');
      return result;
    } catch (e) {
      // Log the error and return fallback
      print('ERROR: Failed to parse setsConfig JSON: "$json", Error: $e');
      return [const SetConfig(reps: 12, power: 40), const SetConfig(reps: 12, power: 40)];
    }
  }

  static String _setsConfigToJson(List<SetConfig> setsConfig) {
    return jsonEncode(setsConfig.map((config) => config.toJson()).toList());
  }
}