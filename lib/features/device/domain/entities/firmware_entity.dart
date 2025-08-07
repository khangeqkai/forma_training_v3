import 'package:freezed_annotation/freezed_annotation.dart';

part 'firmware_entity.freezed.dart';

@freezed
class FirmwareEntity with _$FirmwareEntity {
  const factory FirmwareEntity({
    required String id,
    required String fileName,
    required String version,
    required int fileSize,
    required String downloadUrl,
    required String hardwareVersion,
    required String description,
    required DateTime releaseDate,
    required bool isStable,
    String? crc32Checksum,
    String? releaseNotes,
    List<String>? compatibleDevices,
  }) = _FirmwareEntity;

  const FirmwareEntity._();

  /// Get human-readable file size
  String get fileSizeFormatted {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// Check if firmware is compatible with a specific device
  bool isCompatibleWith(String deviceId) {
    return compatibleDevices?.contains(deviceId) ?? true;
  }

  /// Get firmware type based on stability
  String get firmwareType {
    return isStable ? 'Stable' : 'Beta';
  }

  /// Check if firmware size is within valid OTA limits (100KB - 2MB)
  bool get isValidSize {
    return fileSize >= 100 * 1024 && fileSize <= 2 * 1024 * 1024;
  }

  /// Get age of firmware in days
  int get ageInDays {
    return DateTime.now().difference(releaseDate).inDays;
  }

  /// Check if this is a recent release (within 30 days)
  bool get isRecent {
    return ageInDays <= 30;
  }
}