// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firmware_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FirmwareModelImpl _$$FirmwareModelImplFromJson(Map<String, dynamic> json) =>
    _$FirmwareModelImpl(
      id: json['id'] as String,
      fileName: json['file_name'] as String,
      version: json['version'] as String,
      fileSize: (json['file_size'] as num).toInt(),
      downloadUrl: json['download_url'] as String,
      hardwareVersion: json['hardware_version'] as String,
      description: json['description'] as String,
      releaseDate: DateTime.parse(json['release_date'] as String),
      isStable: json['is_stable'] as bool,
      crc32Checksum: json['crc32_checksum'] as String?,
      releaseNotes: json['release_notes'] as String?,
      compatibleDevices: (json['compatible_devices'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$$FirmwareModelImplToJson(_$FirmwareModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'file_name': instance.fileName,
      'version': instance.version,
      'file_size': instance.fileSize,
      'download_url': instance.downloadUrl,
      'hardware_version': instance.hardwareVersion,
      'description': instance.description,
      'release_date': instance.releaseDate.toIso8601String(),
      'is_stable': instance.isStable,
      'crc32_checksum': instance.crc32Checksum,
      'release_notes': instance.releaseNotes,
      'compatible_devices': instance.compatibleDevices,
    };
