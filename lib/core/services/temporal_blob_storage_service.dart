import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'zstd_compression_service.dart';

/// Service for managing the complete temporal data blob storage pipeline
/// 
/// Handles the full compression/decompression pipeline:
/// RLE+Delta → Zstd → Base64 → Database (and reverse for retrieval)
class TemporalBlobStorageService {
  
  /// Prepare temporal data blob for database storage
  /// 
  /// Pipeline: RLE+Delta compressed data → Zstd compression → Base64 encoding
  static Future<String?> prepareForStorage(Uint8List? rleDeltaCompressedData) async {
    if (rleDeltaCompressedData == null || rleDeltaCompressedData.isEmpty) {
      debugPrint('📦 [TemporalStorage] No RLE+Delta data to store');
      return null;
    }
    
    try {
      debugPrint('📦 [TemporalStorage] Starting storage preparation pipeline...');
      
      // Step 1: Apply additional Zstd compression
      final zstdCompressed = await ZstdCompressionService.compressTemporalBlob(rleDeltaCompressedData);
      final finalData = zstdCompressed ?? rleDeltaCompressedData;
      
      // Step 2: Encode to Base64 for database text storage
      final base64Encoded = base64Encode(finalData);
      
      // Log compression statistics
      final totalCompressionRatio = rleDeltaCompressedData.length / finalData.length;
      final base64Size = base64Encoded.length;
      
      debugPrint('📦 [TemporalStorage] Storage pipeline complete:');
      debugPrint('    RLE+Delta data: ${rleDeltaCompressedData.length} bytes');
      debugPrint('    After Zstd: ${finalData.length} bytes (${totalCompressionRatio.toStringAsFixed(2)}x)');
      debugPrint('    Base64 encoded: $base64Size chars');
      
      return base64Encoded;
    } catch (e) {
      debugPrint('❌ [TemporalStorage] Storage preparation failed: $e');
      // Fallback to simple base64 encoding without Zstd
      return base64Encode(rleDeltaCompressedData);
    }
  }
  
  /// Retrieve temporal data blob from database storage
  /// 
  /// Pipeline: Base64 decoded → Zstd decompression → RLE+Delta compressed data
  static Future<Uint8List?> retrieveFromStorage(String? base64EncodedData) async {
    if (base64EncodedData == null || base64EncodedData.isEmpty) {
      debugPrint('📤 [TemporalStorage] No base64 data to retrieve');
      return null;
    }
    
    try {
      debugPrint('📤 [TemporalStorage] Starting retrieval pipeline...');
      
      // Step 1: Decode from Base64
      final base64Decoded = base64Decode(base64EncodedData);
      
      // Step 2: Try Zstd decompression (will return original if not Zstd compressed)
      final finalData = await ZstdCompressionService.decompressTemporalBlob(base64Decoded);
      
      if (finalData != null) {
        debugPrint('📤 [TemporalStorage] Retrieval complete: ${finalData.length} bytes of RLE+Delta data');
        return finalData;
      } else {
        debugPrint('⚠️ [TemporalStorage] Zstd decompression returned null, using base64 decoded data');
        return base64Decoded;
      }
    } catch (e) {
      debugPrint('❌ [TemporalStorage] Retrieval failed: $e');
      // Fallback to simple base64 decode
      try {
        return base64Decode(base64EncodedData);
      } catch (fallbackError) {
        debugPrint('❌ [TemporalStorage] Fallback base64 decode also failed: $fallbackError');
        return null;
      }
    }
  }
  
  /// Analyze storage efficiency of the temporal blob
  /// 
  /// Provides comprehensive metrics about compression performance
  static Future<Map<String, dynamic>> analyzeStorageEfficiency(
    Uint8List? originalRleData,
    String? storedBase64Data,
  ) async {
    if (originalRleData == null || storedBase64Data == null) {
      return {
        'isValid': false,
        'error': 'Missing data for analysis',
      };
    }
    
    try {
      // Decode the stored data to get intermediate sizes
      final base64Decoded = base64Decode(storedBase64Data);
      final zstdStats = await ZstdCompressionService.getCompressionStats(originalRleData, base64Decoded);
      
      final totalCompressionRatio = originalRleData.length / base64Decoded.length;
      final base64Overhead = storedBase64Data.length / base64Decoded.length;
      
      return {
        'isValid': true,
        'originalRleSize': originalRleData.length,
        'zstdCompressedSize': base64Decoded.length,
        'base64StorageSize': storedBase64Data.length,
        'totalCompressionRatio': totalCompressionRatio,
        'zstdCompressionRatio': zstdStats['compressionRatio'] ?? 1.0,
        'base64Overhead': base64Overhead,
        'totalSpaceSavings': originalRleData.length - base64Decoded.length,
        'totalSpaceSavingsPercent': (100 * (originalRleData.length - base64Decoded.length) / originalRleData.length),
        'pipeline': 'RLE+Delta → Zstd → Base64',
      };
    } catch (e) {
      return {
        'isValid': false,
        'error': 'Analysis failed: $e',
      };
    }
  }
  
  /// Test the round-trip integrity of the storage pipeline
  /// 
  /// Useful for debugging and validation
  static Future<Map<String, dynamic>> testRoundTripIntegrity(Uint8List? originalData) async {
    if (originalData == null) {
      return {
        'success': false,
        'error': 'No original data provided',
      };
    }
    
    try {
      // Prepare for storage
      final stored = await prepareForStorage(originalData);
      if (stored == null) {
        return {
          'success': false,
          'error': 'Storage preparation failed',
        };
      }
      
      // Retrieve from storage
      final retrieved = await retrieveFromStorage(stored);
      if (retrieved == null) {
        return {
          'success': false,
          'error': 'Retrieval failed',
        };
      }
      
      // Compare data integrity
      final isIntact = _compareUint8Lists(originalData, retrieved);
      
      return {
        'success': isIntact,
        'originalSize': originalData.length,
        'retrievedSize': retrieved.length,
        'storedBase64Length': stored.length,
        'dataIntact': isIntact,
        'compressionRatio': originalData.length / retrieved.length,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Round-trip test failed: $e',
      };
    }
  }
  
  /// Compare two Uint8List for equality
  static bool _compareUint8Lists(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}