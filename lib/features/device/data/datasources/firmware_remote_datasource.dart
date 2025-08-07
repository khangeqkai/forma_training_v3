import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../models/firmware_model.dart';

abstract class FirmwareRemoteDataSource {
  Future<List<FirmwareModel>> getFirmwareList();
  Future<FirmwareModel> getFirmwareById(String id);
  Future<Uint8List> downloadFirmware(String downloadUrl);
  Future<Map<String, dynamic>?> getFirmwareManifest(String firmwareId);
}

class FirmwareRemoteDataSourceImpl implements FirmwareRemoteDataSource {
  final SupabaseClient _supabaseClient;
  
  // Firmware bucket configuration
  static const String firmwareBucket = 'firmware-files';
  static const String manifestFileName = 'manifest.json';
  
  FirmwareRemoteDataSourceImpl(this._supabaseClient);

  @override
  Future<List<FirmwareModel>> getFirmwareList() async {
    try {
      // Get list of firmware files from the firmware-files bucket
      final response = await _supabaseClient
          .storage
          .from(firmwareBucket)
          .list();

      final firmwareList = <FirmwareModel>[];
      
      // Filter firmware files (exclude manifest and other non-firmware files)
      final firmwareFiles = response.where((file) => 
        _isFirmwareFile(file.name)
      ).toList();

      // Get the bucket URL for download links
      final bucketUrl = _supabaseClient.storage.from(firmwareBucket).getPublicUrl('');
      final cleanBucketUrl = bucketUrl.substring(0, bucketUrl.lastIndexOf('/'));

      // Create simple FirmwareModel for each file
      for (final file in firmwareFiles) {
        // Parse version from filename (e.g., "firmware_v1.2.3.bin" -> "1.2.3")
        final versionMatch = RegExp(r'v?(\d+\.\d+\.\d+)').firstMatch(file.name);
        final version = versionMatch?.group(1) ?? 'Unknown';

        // Get actual file size from file metadata
        // The FileObject from list() contains metadata with size
        final actualFileSize = file.metadata?['size'] as int? ?? 1024 * 1024;

        final firmware = FirmwareModel(
          id: file.name,
          fileName: file.name,
          version: version,
          fileSize: actualFileSize,
          downloadUrl: '$cleanBucketUrl/${file.name}',
          hardwareVersion: 'FormaDueV3',
          description: 'FormaDueV3 firmware version $version',
          releaseDate: DateTime.tryParse(file.updatedAt?.toString() ?? '') ?? DateTime.now(),
          isStable: !file.name.toLowerCase().contains('beta'),
          crc32Checksum: null, // Will compute during download
          releaseNotes: null,
          compatibleDevices: null,
        );

        firmwareList.add(firmware);
      }

      return firmwareList;
    } on StorageException catch (e) {
      throw _mapStorageException(e);
    } catch (e) {
      throw NetworkFailure(
        'Failed to fetch firmware list: $e',
        'fetch_firmware_list_failed',
      );
    }
  }

  @override
  Future<FirmwareModel> getFirmwareById(String id) async {
    try {
      final firmwareList = await getFirmwareList();
      
      final firmware = firmwareList.firstWhere(
        (f) => f.id == id || f.fileName == id,
        orElse: () => throw const NetworkFailure(
          'Firmware not found',
          'firmware_not_found',
        ),
      );

      return firmware;
    } catch (e) {
      if (e is NetworkFailure) {
        rethrow;
      }
      throw NetworkFailure(
        'Failed to fetch firmware: $e',
        'fetch_firmware_failed',
      );
    }
  }

  @override
  Future<Uint8List> downloadFirmware(String downloadUrl) async {
    try {
      // Extract file path from the download URL
      final uri = Uri.parse(downloadUrl);
      final pathSegments = uri.pathSegments;
      final fileName = pathSegments.last;

      // Download the firmware file as bytes
      final firmwareData = await _supabaseClient
          .storage
          .from(firmwareBucket)
          .download(fileName);

      // Validate size is within OTA limits (100KB - 2MB)
      if (firmwareData.length < 100 * 1024) {
        throw const NetworkFailure(
          'Firmware file too small (< 100KB)',
          'firmware_too_small',
        );
      }
      
      if (firmwareData.length > 2 * 1024 * 1024) {
        throw const NetworkFailure(
          'Firmware file too large (> 2MB)',
          'firmware_too_large',
        );
      }

      return firmwareData;
    } on StorageException catch (e) {
      throw _mapStorageException(e);
    } catch (e) {
      throw NetworkFailure(
        'Failed to download firmware: $e',
        'download_firmware_failed',
      );
    }
  }

  @override
  Future<Map<String, dynamic>?> getFirmwareManifest(String firmwareId) async {
    // Simplified - no manifest needed
    return null;
  }

  // Private helper methods

  bool _isFirmwareFile(String fileName) {
    final firmwareExtensions = ['.bin', '.hex', '.fw', '.firmware'];
    final lowercaseName = fileName.toLowerCase();
    
    return firmwareExtensions.any((ext) => lowercaseName.endsWith(ext)) &&
           !lowercaseName.contains('manifest');
  }


  Failure _mapStorageException(StorageException e) {
    switch (e.statusCode) {
      case '404':
        return const StorageFailure(
          'Firmware file not found',
          'firmware_not_found',
        );
      case '403':
        return const StorageFailure(
          'Access denied to firmware bucket',
          'access_denied',
        );
      case '413':
        return const StorageFailure(
          'Firmware file too large',
          'file_too_large',
        );
      case '429':
        return const StorageFailure(
          'Too many requests. Please try again later.',
          'rate_limited',
        );
      default:
        return StorageFailure(
          e.message,
          'storage_error',
        );
    }
  }
}