import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';

part 'max_pull_chart_data_model.freezed.dart';
part 'max_pull_chart_data_model.g.dart';

@freezed
class MaxPullChartDataModel with _$MaxPullChartDataModel {
  const factory MaxPullChartDataModel({
    required List<MaxPullChartPointModel> dataPoints,
    required List<MaxPullDeviceGroupModel> deviceGroups,
    required DateTime startDate,
    required DateTime endDate,
  }) = _MaxPullChartDataModel;

  factory MaxPullChartDataModel.fromJson(Map<String, dynamic> json) =>
      _$MaxPullChartDataModelFromJson(json);
}

@freezed
class MaxPullChartPointModel with _$MaxPullChartPointModel {
  const factory MaxPullChartPointModel({
    required DateTime date,
    @JsonKey(name: 'device_id') required String deviceId,
    @JsonKey(name: 'device_name') required String deviceName,
    @JsonKey(name: 'max_pull_left') required double maxPullLeft,
    @JsonKey(name: 'max_pull_right') required double maxPullRight,
    @JsonKey(name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
    required Color deviceColor,
  }) = _MaxPullChartPointModel;

  factory MaxPullChartPointModel.fromJson(Map<String, dynamic> json) =>
      _$MaxPullChartPointModelFromJson(json);
}

@freezed
class MaxPullDeviceGroupModel with _$MaxPullDeviceGroupModel {
  const factory MaxPullDeviceGroupModel({
    @JsonKey(name: 'device_id') required String deviceId,
    @JsonKey(name: 'device_name') required String deviceName,
    @JsonKey(name: 'device_color', fromJson: _colorFromHex, toJson: _colorToHex)
    required Color deviceColor,
    required List<MaxPullChartPointModel> points,
  }) = _MaxPullDeviceGroupModel;

  factory MaxPullDeviceGroupModel.fromJson(Map<String, dynamic> json) =>
      _$MaxPullDeviceGroupModelFromJson(json);
}

// Color conversion helpers
Color _colorFromHex(String? hex) {
  if (hex == null || hex.isEmpty) {
    return const Color(0xFF4CAF50); // Default green
  }
  final buffer = StringBuffer();
  if (hex.length == 6 || hex.length == 7) buffer.write('ff');
  buffer.write(hex.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

String _colorToHex(Color color) {
  final a = ((color.a * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
  final r = ((color.r * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
  final g = ((color.g * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
  final b = ((color.b * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
  return '#$a$r$g$b'.toUpperCase();
}

// Extension methods for converting between model and entity
extension MaxPullChartDataModelX on MaxPullChartDataModel {
  MaxPullChartDataEntity toEntity() => MaxPullChartDataEntity(
    dataPoints: dataPoints.map((p) => p.toEntity()).toList(),
    deviceGroups: deviceGroups.map((g) => g.toEntity()).toList(),
    startDate: startDate,
    endDate: endDate,
  );
}

extension MaxPullChartPointModelX on MaxPullChartPointModel {
  MaxPullChartPointEntity toEntity() => MaxPullChartPointEntity(
    date: date,
    deviceId: deviceId,
    deviceName: deviceName,
    maxPullLeft: maxPullLeft,
    maxPullRight: maxPullRight,
    deviceColor: deviceColor,
  );
}

extension MaxPullDeviceGroupModelX on MaxPullDeviceGroupModel {
  MaxPullDeviceGroupEntity toEntity() => MaxPullDeviceGroupEntity(
    deviceId: deviceId,
    deviceName: deviceName,
    deviceColor: deviceColor,
    points: points.map((p) => p.toEntity()).toList(),
  );
}