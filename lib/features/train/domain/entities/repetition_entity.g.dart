// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repetition_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RepetitionEntityImpl _$$RepetitionEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$RepetitionEntityImpl(
      id: json['id'] as String,
      type: $enumDecode(_$RepetitionTypeEnumMap, json['type']),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      targetLoad: (json['targetLoad'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$RepetitionEntityImplToJson(
        _$RepetitionEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'durationSeconds': instance.durationSeconds,
      'targetLoad': instance.targetLoad,
    };

const _$RepetitionTypeEnumMap = {
  RepetitionType.left: 'left',
  RepetitionType.right: 'right',
  RepetitionType.rest: 'rest',
};
