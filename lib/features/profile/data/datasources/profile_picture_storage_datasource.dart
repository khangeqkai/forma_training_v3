import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import '../../../../core/errors/failures.dart';

class ProfilePictureStorageDataSource {
  final SupabaseClient _supabaseClient;
  final String _bucketName = 'profile-pictures';

  ProfilePictureStorageDataSource({
    SupabaseClient? supabaseClient,
  }) : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  /// Upload a profile picture to Supabase Storage
  /// Returns the public URL of the uploaded image
  Future<String> uploadProfilePicture({
    required String userId,
    required XFile imageFile,
  }) async {
    try {
      // Compress and prepare the file
      final compressedData = await _compressImage(imageFile);
      
      // Use a fixed filename per user without extension to automatically overwrite old images
      // This prevents orphaned files when user changes image format (jpg -> png)
      // XFile.name, not .path: in a browser the path is a blob: URL with no
      // file extension, while name is the picked file's real name everywhere.
      final extension = path.extension(imageFile.name);
      final fileName = '${userId}_profile';  // Fixed name per user, no extension
      final filePath = 'profile_pictures/$fileName';

      // Upload to Supabase Storage
      await _supabaseClient.storage
          .from(_bucketName)
          .uploadBinary(
            filePath,
            compressedData,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _getContentType(extension),
            ),
          );

      // Get the public URL with cache-busting parameter
      final publicUrl = _supabaseClient.storage
          .from(_bucketName)
          .getPublicUrl(filePath);
      
      // Add timestamp to URL to force cache refresh
      final urlWithTimestamp = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      return urlWithTimestamp;
    } catch (e) {
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  /// Delete a profile picture from Supabase Storage. Throws a
  /// [StorageFailure] when it can't: the file sits at a public URL, so a
  /// photo the user removed must not stay reachable unnoticed. Removing a
  /// file that is already gone succeeds, so a retry is safe.
  Future<void> deleteProfilePicture(String imageUrl) async {
    // Extract file path from URL (remove query parameters first)
    final urlWithoutParams = imageUrl.split('?').first;
    final filePath = _extractFilePathFromUrl(urlWithoutParams);
    if (filePath == null) {
      throw StorageFailure(
        'Could not find the stored photo for $urlWithoutParams',
        'delete_failed',
      );
    }
    try {
      await _supabaseClient.storage.from(_bucketName).remove([filePath]);
    } catch (e) {
      throw StorageFailure('Failed to delete profile picture: $e', 'delete_failed');
    }
  }

  /// Compress image to reduce file size
  Future<Uint8List> _compressImage(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    
    // Basic size check - limit to 10MB
    if (bytes.length > 10 * 1024 * 1024) {
      final fileSizeMB = (bytes.length / (1024 * 1024)).toStringAsFixed(1);
      throw ValidationFailure(
        'Image is too large (${fileSizeMB}MB). Please select an image smaller than 10MB or reduce the image quality in your photo editor.',
        'FILE_TOO_LARGE',
      );
    }
    
    return bytes;
  }

  /// Get content type based on file extension
  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  /// Extract file path from Supabase Storage URL
  String? _extractFilePathFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      
      // URL format: https://[project].supabase.co/storage/v1/object/public/profile-pictures/profile_pictures/[filename]
      // We need to extract: profile_pictures/[filename]
      
      // Method 1: Split by bucket name and take everything after
      if (url.contains('/$_bucketName/')) {
        final parts = url.split('/$_bucketName/');
        if (parts.length > 1) {
          return parts[1]; // This will be "profile_pictures/filename.jpg"
        }
      }
      
      // Method 2: Use path segments (fallback)
      final pathSegments = uri.pathSegments;
      final bucketIndex = pathSegments.indexOf(_bucketName);
      if (bucketIndex != -1 && bucketIndex < pathSegments.length - 1) {
        return pathSegments.sublist(bucketIndex + 1).join('/');
      }
      
      return null;
    } catch (e) {
      // Log error silently for monitoring purposes
      return null;
    }
  }

  /// Validate image file
  static bool isValidImageFile(XFile file) {
    final extension = path.extension(file.name).toLowerCase();
    return ['.jpg', '.jpeg', '.png', '.gif', '.webp'].contains(extension);
  }
}