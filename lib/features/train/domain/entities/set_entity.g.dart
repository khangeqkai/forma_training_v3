// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SetEntityImpl _$$SetEntityImplFromJson(Map<String, dynamic> json) =>
    _$SetEntityImpl(
      id: json['id'] as String,
      name: json['name'] as String?,
      repetitions: (json['repetitions'] as List<dynamic>)
          .map((e) => RepetitionEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      orderIndex: (json['orderIndex'] as num).toInt(),
    );

Map<String, dynamic> _$$SetEntityImplToJson(_$SetEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'repetitions': instance.repetitions,
      'orderIndex': instance.orderIndex,
    };
