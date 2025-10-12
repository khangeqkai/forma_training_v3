// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'max_pull_chart_data_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MaxPullChartDataModelImpl _$$MaxPullChartDataModelImplFromJson(
        Map<String, dynamic> json) =>
    _$MaxPullChartDataModelImpl(
      dataPoints: (json['dataPoints'] as List<dynamic>)
          .map(
              (e) => MaxPullChartPointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      deviceGroups: (json['deviceGroups'] as List<dynamic>)
          .map((e) =>
              MaxPullDeviceGroupModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
    );

Map<String, dynamic> _$$MaxPullChartDataModelImplToJson(
        _$MaxPullChartDataModelImpl instance) =>
    <String, dynamic>{
      'dataPoints': instance.dataPoints,
      'deviceGroups': instance.deviceGroups,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
    };

_$MaxPullChartPointModelImpl _$$MaxPullChartPointModelImplFromJson(
        Map<String, dynamic> json) =>
    _$MaxPullChartPointModelImpl(
      date: DateTime.parse(json['date'] as String),
      deviceId: json['device_id'] as String,
      deviceName: json['device_name'] as String,
      maxPullLeft: (json['max_pull_left'] as num).toDouble(),
      maxPullRight: (json['max_pull_right'] as num).toDouble(),
      deviceColor: _colorFromHex(json['device_color'] as String?),
    );

Map<String, dynamic> _$$MaxPullChartPointModelImplToJson(
        _$MaxPullChartPointModelImpl instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'device_id': instance.deviceId,
      'device_name': instance.deviceName,
      'max_pull_left': instance.maxPullLeft,
      'max_pull_right': instance.maxPullRight,
      'device_color': _colorToHex(instance.deviceColor),
    };

_$MaxPullDeviceGroupModelImpl _$$MaxPullDeviceGroupModelImplFromJson(
        Map<String, dynamic> json) =>
    _$MaxPullDeviceGroupModelImpl(
      deviceId: json['device_id'] as String,
      deviceName: json['device_name'] as String,
      deviceColor: _colorFromHex(json['device_color'] as String?),
      points: (json['points'] as List<dynamic>)
          .map(
              (e) => MaxPullChartPointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$MaxPullDeviceGroupModelImplToJson(
        _$MaxPullDeviceGroupModelImpl instance) =>
    <String, dynamic>{
      'device_id': instance.deviceId,
      'device_name': instance.deviceName,
      'device_color': _colorToHex(instance.deviceColor),
      'points': instance.points,
    };
