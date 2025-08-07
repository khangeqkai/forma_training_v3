import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/firmware_entity.dart';

part 'firmware_model.freezed.dart';
part 'firmware_model.g.dart';

@freezed
class FirmwareModel with _$FirmwareModel {
  const factory FirmwareModel({
    required String id,
    @JsonKey(name: 'file_name') required String fileName,
    required String version,
    @JsonKey(name: 'file_size') required int fileSize,
    @JsonKey(name: 'download_url') required String downloadUrl,
    @JsonKey(name: 'hardware_version') required String hardwareVersion,
    required String description,
    @JsonKey(name: 'release_date') required DateTime releaseDate,
    @JsonKey(name: 'is_stable') required bool isStable,
    @JsonKey(name: 'crc32_checksum') String? crc32Checksum,
    @JsonKey(name: 'release_notes') String? releaseNotes,
    @JsonKey(name: 'compatible_devices') List<String>? compatibleDevices,
  }) = _FirmwareModel;

  factory FirmwareModel.fromJson(Map<String, dynamic> json) =>
      _$FirmwareModelFromJson(json);

}

extension FirmwareModelX on FirmwareModel {
  FirmwareEntity toEntity() => FirmwareEntity(
        id: id,
        fileName: fileName,
        version: version,
        fileSize: fileSize,
        downloadUrl: downloadUrl,
        hardwareVersion: hardwareVersion,
        description: description,
        releaseDate: releaseDate,
        isStable: isStable,
        crc32Checksum: crc32Checksum,
        releaseNotes: releaseNotes,
        compatibleDevices: compatibleDevices,
      );

  static FirmwareModel fromEntity(FirmwareEntity entity) => FirmwareModel(
        id: entity.id,
        fileName: entity.fileName,
        version: entity.version,
        fileSize: entity.fileSize,
        downloadUrl: entity.downloadUrl,
        hardwareVersion: entity.hardwareVersion,
        description: entity.description,
        releaseDate: entity.releaseDate,
        isStable: entity.isStable,
        crc32Checksum: entity.crc32Checksum,
        releaseNotes: entity.releaseNotes,
        compatibleDevices: entity.compatibleDevices,
      );

}