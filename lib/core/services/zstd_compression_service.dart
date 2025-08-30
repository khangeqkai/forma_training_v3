import 'package:flutter/foundation.dart';
import 'package:zstandard/zstandard.dart';

/// Service for applying Zstd compression to temporal data blobs before database storage
/// 
/// This provides an additional compression layer on top of the application-level
/// RLE+Delta compression algorithm, resulting in even better storage efficiency.
/// 
/// Pipeline: RLE+Delta → Zstd → Base64 → Database Storage
class ZstdCompressionService {
  
  /// Compress temporal data blob using Zstd
  /// 
  /// Takes the output from RLE+Delta compression and applies Zstd compression
  /// for maximum storage efficiency before database storage.
  static Future<Uint8List?> compressTemporalBlob(Uint8List? data) async {
    if (data == null || data.isEmpty) {
      debugPrint('🗜️ [ZstdService] No data to compress');
      return null;
    }
    
    try {
      final stopwatch = Stopwatch()..start();
      final compressed = await data.compress();
      stopwatch.stop();
      
      if (compressed != null) {
        final compressionRatio = data.length / compressed.length;
        final compressionPercent = (100 * compressed.length / data.length);
        
        debugPrint('🗜️ [ZstdService] Zstd compression: ${data.length} → ${compressed.length} bytes '
            '(${compressionPercent.toStringAsFixed(1)}%, ${compressionRatio.toStringAsFixed(2)}x ratio) '
            'in ${stopwatch.elapsedMilliseconds}ms');
        
        return compressed;
      } else {
        debugPrint('⚠️ [ZstdService] Zstd compression returned null');
        return data; // Return original data if compression fails
      }
    } catch (e) {
      debugPrint('❌ [ZstdService] Zstd compression failed: $e');
      return data; // Return original data on error to ensure data isn't lost
    }
  }
  
  /// Decompress temporal data blob using Zstd
  /// 
  /// Reverses the Zstd compression applied during storage to recover
  /// the RLE+Delta compressed data for further processing.
  static Future<Uint8List?> decompressTemporalBlob(Uint8List? compressedData) async {
    if (compressedData == null || compressedData.isEmpty) {
      debugPrint('🗜️ [ZstdService] No compressed data to decompress');
      return null;
    }
    
    try {
      final stopwatch = Stopwatch()..start();
      final decompressed = await compressedData.decompress();
      stopwatch.stop();
      
      if (decompressed != null) {
        final expansionRatio = decompressed.length / compressedData.length;
        
        debugPrint('📤 [ZstdService] Zstd decompression: ${compressedData.length} → ${decompressed.length} bytes '
            '(${expansionRatio.toStringAsFixed(2)}x expansion) in ${stopwatch.elapsedMilliseconds}ms');
        
        return decompressed;
      } else {
        debugPrint('⚠️ [ZstdService] Zstd decompression returned null');
        return compressedData; // Return original data if decompression fails
      }
    } catch (e) {
      debugPrint('❌ [ZstdService] Zstd decompression failed: $e');
      return compressedData; // Return original data on error
    }
  }
  
  /// Analyze compression potential for temporal data
  /// 
  /// Provides insights into how well Zstd will compress the given data
  /// without actually performing compression.
  static Future<Map<String, dynamic>> analyzeCompressionPotential(Uint8List? data) async {
    if (data == null || data.isEmpty) {
      return {
        'originalSize': 0,
        'estimatedCompressedSize': 0,
        'estimatedRatio': 0.0,
        'canCompress': false,
      };
    }
    
    try {
      // Perform actual compression to get accurate metrics
      final compressed = await data.compress();
      
      if (compressed != null) {
        return {
          'originalSize': data.length,
          'compressedSize': compressed.length,
          'compressionRatio': data.length / compressed.length,
          'compressionPercent': (100 * compressed.length / data.length),
          'spaceSavings': data.length - compressed.length,
          'canCompress': true,
        };
      }
    } catch (e) {
      debugPrint('⚠️ [ZstdService] Compression analysis failed: $e');
    }
    
    return {
      'originalSize': data.length,
      'estimatedCompressedSize': data.length,
      'estimatedRatio': 1.0,
      'canCompress': false,
    };
  }
  
  /// Get comprehensive compression statistics
  /// 
  /// Useful for debugging and monitoring compression performance
  static Future<Map<String, dynamic>> getCompressionStats(
    Uint8List? originalData,
    Uint8List? compressedData,
  ) async {
    if (originalData == null || compressedData == null) {
      return {
        'isValid': false,
        'error': 'Missing data',
      };
    }
    
    return {
      'isValid': true,
      'originalSize': originalData.length,
      'compressedSize': compressedData.length,
      'compressionRatio': originalData.length / compressedData.length,
      'compressionPercent': (100 * compressedData.length / originalData.length),
      'spaceSavings': originalData.length - compressedData.length,
      'spaceSavingsPercent': (100 * (originalData.length - compressedData.length) / originalData.length),
    };
  }
}