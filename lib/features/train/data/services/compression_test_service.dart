import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import 'dual_stream_compression_service.dart';
import 'high_frequency_data_collection_service.dart';

/// Test service to validate dual-stream compression implementation
class CompressionTestService {
  
  /// Generate realistic test data similar to actual training sessions
  static List<(double, HandSelection)> generateTestData({
    int sampleCount = 1000,
    double baselineForce = 50.0,
    int sideChanges = 3,
  }) {
    final random = Random();
    final samples = <(double, HandSelection)>[];
    
    double currentForce = baselineForce;
    HandSelection currentSide = HandSelection.right;
    int nextSideChange = sampleCount ~/ (sideChanges + 1);
    
    for (int i = 0; i < sampleCount; i++) {
      // Simulate force variations (±5kg typical, occasional spikes)
      final variation = random.nextGaussian() * 3.0; // Normal distribution
      final spike = random.nextDouble() < 0.05 ? random.nextDouble() * 20 : 0; // 5% chance of spike
      currentForce = (baselineForce + variation + spike).clamp(5.0, 150.0);
      
      // Change sides at predetermined intervals
      if (i == nextSideChange && sideChanges > 0) {
        currentSide = currentSide == HandSelection.right ? 
                     HandSelection.left : HandSelection.right;
        nextSideChange += sampleCount ~/ (sideChanges + 1);
        sideChanges--;
      }
      
      samples.add((currentForce, currentSide));
    }
    
    return samples;
  }
  
  /// Test compression and decompression with various data patterns
  static Future<Map<String, dynamic>> runCompressionTests() async {
    final testResults = <String, dynamic>{};
    
    // Test 1: Small dataset (similar to your 61.6s session)
    debugPrint('🧪 [CompressionTest] Running small dataset test...');
    final smallData = generateTestData(sampleCount: 200, sideChanges: 2);
    final smallResults = await _testCompressionCycle('small_dataset', smallData);
    testResults['small_dataset'] = smallResults;
    
    // Test 2: Medium dataset (5-minute session)
    debugPrint('🧪 [CompressionTest] Running medium dataset test...');
    final mediumData = generateTestData(sampleCount: 1500, sideChanges: 5);
    final mediumResults = await _testCompressionCycle('medium_dataset', mediumData);
    testResults['medium_dataset'] = mediumResults;
    
    // Test 3: Large dataset (30-minute session)
    debugPrint('🧪 [CompressionTest] Running large dataset test...');
    final largeData = generateTestData(sampleCount: 9000, sideChanges: 15);
    final largeResults = await _testCompressionCycle('large_dataset', largeData);
    testResults['large_dataset'] = largeResults;
    
    // Test 4: Edge case - no side changes
    debugPrint('🧪 [CompressionTest] Running no side changes test...');
    final noChangesData = generateTestData(sampleCount: 500, sideChanges: 0);
    final noChangesResults = await _testCompressionCycle('no_side_changes', noChangesData);
    testResults['no_side_changes'] = noChangesResults;
    
    // Test 5: Edge case - frequent side changes
    debugPrint('🧪 [CompressionTest] Running frequent changes test...');
    final frequentChangesData = generateTestData(sampleCount: 500, sideChanges: 50);
    final frequentResults = await _testCompressionCycle('frequent_changes', frequentChangesData);
    testResults['frequent_changes'] = frequentResults;
    
    return testResults;
  }
  
  /// Test complete compression/decompression cycle
  static Future<Map<String, dynamic>> _testCompressionCycle(
    String testName, 
    List<(double, HandSelection)> testData
  ) async {
    final sessionStart = DateTime.now();
    
    try {
      // Step 1: Compress data
      final startCompress = DateTime.now();
      final compressed = await DualStreamCompressionService.compress(testData);
      final compressTime = DateTime.now().difference(startCompress).inMicroseconds;
      
      if (compressed == null) {
        return {'error': 'Compression failed', 'testName': testName};
      }
      
      // Step 2: Decompress data
      final startDecompress = DateTime.now();
      final decompressed = await DualStreamCompressionService.decompress(compressed, sessionStart);
      final decompressTime = DateTime.now().difference(startDecompress).inMicroseconds;
      
      // Step 3: Validate data integrity
      final isValid = _validateDataIntegrity(testData, decompressed);
      
      // Step 4: Calculate statistics
      final originalSize = testData.length * 8; // Estimate: 8 bytes per sample
      final compressionRatio = compressed.length / originalSize;
      
      final results = {
        'testName': testName,
        'sampleCount': testData.length,
        'originalSizeBytes': originalSize,
        'compressedSizeBytes': compressed.length,
        'compressionRatio': compressionRatio,
        'compressionPercent': '${(compressionRatio * 100).toStringAsFixed(1)}%',
        'spaceSavings': '${((1 - compressionRatio) * 100).toStringAsFixed(1)}%',
        'compressionTimeMicros': compressTime,
        'decompressionTimeMicros': decompressTime,
        'dataIntegrityValid': isValid,
        'decompressedCount': decompressed.length,
      };
      
      // Log results
      debugPrint('📊 [CompressionTest] $testName: '
          '${testData.length} samples → ${compressed.length} bytes '
          '(${results['spaceSavings']} savings)');
      
      if (!isValid) {
        debugPrint('❌ [CompressionTest] Data integrity check failed for $testName');
      }
      
      return results;
    } catch (e) {
      debugPrint('❌ [CompressionTest] Error in $testName: $e');
      return {'error': e.toString(), 'testName': testName};
    }
  }
  
  /// Validate that decompressed data matches original data
  static bool _validateDataIntegrity(
    List<(double, HandSelection)> original,
    List<(DateTime, HandSelection, double)> decompressed
  ) {
    if (original.length != decompressed.length) {
      debugPrint('❌ Length mismatch: ${original.length} vs ${decompressed.length}');
      return false;
    }
    
    for (int i = 0; i < original.length; i++) {
      final orig = original[i];
      final decomp = decompressed[i];
      
      // Check force values (allow small floating point differences)
      final forceDiff = (orig.$1 - decomp.$3).abs();
      if (forceDiff > 0.1) { // 0.1kg tolerance
        debugPrint('❌ Force mismatch at index $i: ${orig.$1} vs ${decomp.$3}');
        return false;
      }
      
      // Check hand selection
      if (orig.$2 != decomp.$2) {
        debugPrint('❌ Hand mismatch at index $i: ${orig.$2} vs ${decomp.$2}');
        return false;
      }
    }
    
    return true;
  }
  
  /// Test the HighFrequencyDataCollectionService integration
  static Future<Map<String, dynamic>> testServiceIntegration() async {
    final service = HighFrequencyDataCollectionService();
    
    // Generate test session
    final testData = generateTestData(sampleCount: 300, sideChanges: 3);
    
    // Add data points to service and count events generated
    int totalEventsGenerated = 0;
    for (final sample in testData) {
      final eventsGenerated = service.addDataPoint(sample.$1, sample.$2);
      totalEventsGenerated += eventsGenerated;
    }
    
    // Get compression preview
    final previewStats = service.previewCompressionStats();
    
    // Get final compressed data
    final compressed = await service.getFinalCompressedData();
    
    // Get service statistics
    final stats = service.getStatistics();
    final sampleRateStats = service.getSampleRateStats();
    
    return {
      'testDataCount': testData.length,
      'totalEventsGenerated': totalEventsGenerated,
      'compressedSize': compressed?.length ?? 0,
      'previewStats': previewStats,
      'serviceStats': stats,
      'sampleRateStats': sampleRateStats,
    };
  }
}

/// Extension to generate Gaussian random numbers
extension RandomGaussian on Random {
  double nextGaussian() {
    double u1 = nextDouble();
    double u2 = nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }
}