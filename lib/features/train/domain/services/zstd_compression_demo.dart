import 'package:flutter/foundation.dart';
import '../../../../core/services/temporal_blob_storage_service.dart';
import '../../../../core/services/zstd_compression_service.dart';
import 'rle_delta_compression_service.dart';
import '../../../device/domain/entities/training_session_entity.dart';

/// Demo service to showcase the complete compression pipeline with Zstd
/// 
/// This demonstrates the full pipeline:
/// Raw Force Data → RLE+Delta → Zstd → Base64 → Storage
class ZstdCompressionDemo {
  
  /// Demo the complete compression pipeline with real-world-like data
  static Future<void> demonstrateCompressionPipeline() async {
    debugPrint('🚀 [ZstdDemo] Starting compression pipeline demonstration...');
    
    // Step 1: Create synthetic force data similar to a real max pull session
    final syntheticForceData = _generateSyntheticForceData();
    debugPrint('📊 [ZstdDemo] Generated ${syntheticForceData.length} synthetic force data points');
    
    // Step 2: Apply RLE+Delta compression (existing algorithm)
    final rleDeltaCompressed = await RleDeltaCompressionService.compress(
      forceData: syntheticForceData,
    );
    
    if (rleDeltaCompressed == null) {
      debugPrint('❌ [ZstdDemo] RLE+Delta compression failed');
      return;
    }
    
    final originalSize = syntheticForceData.length * 3; // ~3 bytes per sample
    final rleDeltaRatio = originalSize / rleDeltaCompressed.length;
    debugPrint('🗜️ [ZstdDemo] RLE+Delta compression: $originalSize → ${rleDeltaCompressed.length} bytes (${rleDeltaRatio.toStringAsFixed(2)}x)');
    
    // Step 3: Apply additional Zstd compression
    final zstdCompressed = await ZstdCompressionService.compressTemporalBlob(rleDeltaCompressed);
    
    if (zstdCompressed == null) {
      debugPrint('❌ [ZstdDemo] Zstd compression failed');
      return;
    }
    
    final totalCompressionRatio = originalSize / zstdCompressed.length;
    debugPrint('🎯 [ZstdDemo] Total compression: $originalSize → ${zstdCompressed.length} bytes (${totalCompressionRatio.toStringAsFixed(2)}x)');
    
    // Step 4: Test the complete storage pipeline
    final storageReady = await TemporalBlobStorageService.prepareForStorage(rleDeltaCompressed);
    
    if (storageReady == null) {
      debugPrint('❌ [ZstdDemo] Storage preparation failed');
      return;
    }
    
    debugPrint('💾 [ZstdDemo] Storage-ready base64: ${storageReady.length} characters');
    
    // Step 5: Test round-trip integrity
    final retrieved = await TemporalBlobStorageService.retrieveFromStorage(storageReady);
    
    if (retrieved == null) {
      debugPrint('❌ [ZstdDemo] Storage retrieval failed');
      return;
    }
    
    final integrityOk = _compareUint8Lists(rleDeltaCompressed, retrieved);
    debugPrint('✅ [ZstdDemo] Round-trip integrity: ${integrityOk ? "PASSED" : "FAILED"}');
    
    // Step 6: Analyze compression efficiency
    final efficiency = await TemporalBlobStorageService.analyzeStorageEfficiency(
      rleDeltaCompressed,
      storageReady,
    );
    
    if (efficiency['isValid']) {
      debugPrint('📈 [ZstdDemo] Compression Analysis:');
      debugPrint('    RLE+Delta size: ${efficiency['originalRleSize']} bytes');
      debugPrint('    After Zstd: ${efficiency['zstdCompressedSize']} bytes');
      debugPrint('    Base64 storage: ${efficiency['base64StorageSize']} chars');
      debugPrint('    Total compression: ${efficiency['totalCompressionRatio'].toStringAsFixed(2)}x');
      debugPrint('    Space savings: ${efficiency['totalSpaceSavingsPercent'].toStringAsFixed(1)}%');
    }
    
    debugPrint('🎉 [ZstdDemo] Compression pipeline demonstration complete!');
  }
  
  /// Generate synthetic force data that mimics a real max pull session
  static List<(double, HandSelection)> _generateSyntheticForceData() {
    final data = <(double, HandSelection)>[];
    
    // Simulate a 30-second max pull session with rest periods
    for (int i = 0; i < 1800; i++) { // 30 seconds * 60Hz = 1800 samples
      
      if (i < 300 || (i > 600 && i < 900) || (i > 1200 && i < 1500)) {
        // Active pulling periods
        final baseForce = 25.0 + (5.0 * (i / 1800)); // Gradual increase
        final noise = (i % 10 - 5) * 0.5; // Small noise
        final force = baseForce + noise;
        
        // Alternate hands
        final handIndex = (i ~/ 150) % 2; // Switch hands every 2.5 seconds
        final hand = handIndex == 0 ? HandSelection.left : HandSelection.right;
        data.add((force, hand));
      } else {
        // Rest periods - zero force
        data.add((0.0, HandSelection.none));
      }
    }
    
    return data;
  }
  
  /// Compare two Uint8List for equality
  static bool _compareUint8Lists(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
  
  /// Test Zstd compression with different data patterns
  static Future<void> testCompressionWithDifferentPatterns() async {
    debugPrint('🧪 [ZstdDemo] Testing compression with different data patterns...');
    
    // Test 1: Highly repetitive data (should compress very well)
    final repetitiveData = Uint8List.fromList(List.filled(1000, 42));
    await _testPattern('Highly Repetitive', repetitiveData);
    
    // Test 2: Random data (should compress poorly)
    final randomData = Uint8List.fromList(List.generate(1000, (i) => i % 256));
    await _testPattern('Sequential Pattern', randomData);
    
    // Test 3: Typical force data pattern (mixed compression)
    final forcePattern = Uint8List(1000);
    for (int i = 0; i < 1000; i++) {
      if (i % 100 < 20) {
        forcePattern[i] = 0; // Rest periods (20% of time)
      } else {
        forcePattern[i] = (25 + (i % 30)).clamp(0, 255); // Varying force
      }
    }
    await _testPattern('Force Data Pattern', forcePattern);
    
    debugPrint('🎯 [ZstdDemo] Pattern testing complete!');
  }
  
  static Future<void> _testPattern(String patternName, Uint8List data) async {
    final compressed = await ZstdCompressionService.compressTemporalBlob(data);
    
    if (compressed != null) {
      final ratio = data.length / compressed.length;
      final percent = (100 * compressed.length / data.length);
      debugPrint('📊 [$patternName]: ${data.length} → ${compressed.length} bytes (${ratio.toStringAsFixed(2)}x, ${percent.toStringAsFixed(1)}%)');
    } else {
      debugPrint('❌ [$patternName]: Compression failed');
    }
  }
}