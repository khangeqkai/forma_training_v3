import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';

/// RLE + Delta + Side Packing Compression Service
/// Implements the efficient 60Hz weight compression algorithm with:
/// - Run-Length Encoding for zero sequences
/// - Delta encoding with ZigZag for active samples
/// - Side bit packing (Left/Right hand) with zero overhead
/// - Noise clamping below 5.0kg threshold
/// 
/// Achieves 3-7x compression ratio for typical max pull sessions
class RleDeltaCompressionService {
  // Constants
  static const double _noiseThreshold = 5.0; // kg - below this is treated as 0
  static const double _scaleFactor = 10.0; // Convert to 0.1kg precision
  
  // Stream tags
  static const int _tagZeroRun = 0x00;
  static const int _tagActiveSample = 0x01;
  
  /// Compress force data using RLE + Delta + Side Packing algorithm
  /// 
  /// Input: List of (force in kg, hand selection) samples at 60Hz
  /// Output: Compressed byte stream with 3-7x compression ratio
  static Future<Uint8List?> compress({
    required List<(double, HandSelection)> forceData,
  }) async {
    if (forceData.isEmpty) {
      return null;
    }
    
    try {
      final buffer = BytesBuilder();
      int lastActiveValue = 0; // Baseline for delta encoding
      int zeroRunLength = 0;
      
      debugPrint('🗜️ [RLE-Delta] Compressing ${forceData.length} samples');
      
      for (final sample in forceData) {
        final (force, hand) = sample;
        
        // Step 1: Quantize to 0.1kg precision
        final quantized = (force * _scaleFactor).round();
        
        // Step 2: Clamp noise below threshold
        final value = quantized < (_noiseThreshold * _scaleFactor).round() ? 0 : quantized;
        
        if (value == 0) {
          // Accumulate zero run
          zeroRunLength++;
        } else {
          // First, emit any accumulated zero run
          if (zeroRunLength > 0) {
            _writeZeroRun(buffer, zeroRunLength);
            zeroRunLength = 0;
          }
          
          // Now encode the active sample
          final delta = value - lastActiveValue;
          final sideBit = _handToSideBit(hand);
          
          // ZigZag encode the delta
          final zigzagDelta = _zigzagEncode(delta);
          
          // Pack side bit into LSB
          final packed = (zigzagDelta << 1) | sideBit;
          
          // Write active sample tag and packed data
          buffer.addByte(_tagActiveSample);
          _writeVarint(buffer, packed);
          
          // Update baseline
          lastActiveValue = value;
        }
      }
      
      // Don't forget trailing zeros
      if (zeroRunLength > 0) {
        _writeZeroRun(buffer, zeroRunLength);
      }
      
      final compressed = buffer.toBytes();
      
      // Calculate compression stats  
      final originalSize = forceData.length * 3; // ~3 bytes per sample (2 for weight + 1 for side)
      final compressedSize = compressed.length;
      final ratio = (100.0 * compressedSize / originalSize).toStringAsFixed(1);
      
      debugPrint('🗜️ [RLE-Delta] Compression complete: $originalSize→$compressedSize bytes ($ratio%)');
      
      return compressed;
    } catch (e) {
      // Samples that can't be compressed are an error, never "no data"
      throw StateError('Force samples could not be compressed: $e');
    }
  }
  
  /// Decompress RLE + Delta compressed data back to force samples
  /// 
  /// Returns: List of (timestamp_ms, force_kg, hand) tuples
  static Future<List<(double, double, HandSelection)>?> decompress({
    required Uint8List? compressedData,
  }) async {
    if (compressedData == null || compressedData.isEmpty) {
      return null;
    }
    
    try {
      final samples = <(double, double, HandSelection)>[];
      int offset = 0;
      int lastActiveValue = 0;
      double timestampMs = 0.0;
      const double sampleIntervalMs = 1000.0 / 60.0; // 60Hz = 16.67ms per sample
      
      // debugPrint('📊 [RLE-Delta] Decompressing ${compressedData.length} bytes');
      
      while (offset < compressedData.length) {
        if (offset >= compressedData.length) {
          break;
        }
        
        final tag = compressedData[offset++];
        
        
        if (tag == _tagZeroRun) {
          // Read run length
          final (runLength, newOffset) = _readVarint(compressedData, offset);
          offset = newOffset;
          
          // Bounds check to prevent memory exhaustion from corrupted data
          if (runLength > 1000000) { // Max 1M samples per run
            return null; // Return null for corrupted data
          }
          
          // Emit N zero samples
          for (int i = 0; i < runLength; i++) {
            samples.add((timestampMs, 0.0, HandSelection.none));
            timestampMs += sampleIntervalMs;
          }
        } else if (tag == _tagActiveSample) {
          // Read packed data
          final (packed, newOffset) = _readVarint(compressedData, offset);
          offset = newOffset;
          
          // Extract side bit and delta
          final sideBit = packed & 1;
          final zigzagDelta = packed >> 1;
          final delta = _zigzagDecode(zigzagDelta);
          
          // Reconstruct value
          final value = lastActiveValue + delta;
          lastActiveValue = value;
          
          // Convert back to kg
          final forceKg = value / _scaleFactor;
          final hand = _sideBitToHand(sideBit);
          
          samples.add((timestampMs, forceKg, hand));
          timestampMs += sampleIntervalMs;
        } else {
          // Reset delta baseline when we hit corruption to prevent cascade errors
          if ((offset - 1) < 50) { // Only reset if corruption is near the start
            lastActiveValue = 0;
          }
          continue;
        }
      }
      
      // debugPrint('📊 [RLE-Delta] Decompressed ${samples.length} samples');
      return samples;
    } catch (e) {
      debugPrint('❌ [RLE-Delta] Decompression failed: $e');
      return null;
    }
  }
  
  /// Get compression statistics for analysis
  static Map<String, dynamic> analyzeCompressionPotential({
    required List<(double, HandSelection)> forceData,
  }) {
    if (forceData.isEmpty) {
      return {'isEmpty': true};
    }
    
    // Analyze data patterns
    int zeroCount = 0;
    int activeCount = 0;
    int handSwitches = 0;
    final deltas = <int>[];
    int lastActiveValue = 0;
    HandSelection? lastHand;
    
    for (final (force, hand) in forceData) {
      final value = (force * _scaleFactor).round();
      final clamped = value < (_noiseThreshold * _scaleFactor).round() ? 0 : value;
      
      if (clamped == 0) {
        zeroCount++;
      } else {
        activeCount++;
        deltas.add(clamped - lastActiveValue);
        lastActiveValue = clamped;
        
        if (lastHand != null && lastHand != hand) {
          handSwitches++;
        }
        lastHand = hand;
      }
    }
    
    // Calculate estimated sizes
    final rawSize = forceData.length * 3; // 3 bytes per sample
    
    // Estimate compressed size
    // Zero runs: ~2 bytes per run (tag + varint)
    // Active samples: ~2-3 bytes each (tag + varint with delta)
    final zeroRuns = _countRuns(forceData.map((s) => s.$1 < _noiseThreshold ? 0.0 : s.$1).toList());
    final estimatedCompressed = (zeroRuns * 2) + (activeCount * 2.5);
    
    return {
      'totalSamples': forceData.length,
      'zeroSamples': zeroCount,
      'activeSamples': activeCount,
      'zeroPercentage': '${(100.0 * zeroCount / forceData.length).toStringAsFixed(1)}%',
      'handSwitches': handSwitches,
      'uniqueDeltas': deltas.toSet().length,
      'estimatedRawSize': rawSize,
      'estimatedCompressedSize': estimatedCompressed.round(),
      'estimatedRatio': '${(100.0 * estimatedCompressed / rawSize).toStringAsFixed(1)}%',
      'compressionFactor': '${(rawSize / estimatedCompressed).toStringAsFixed(1)}x',
    };
  }
  
  // Helper: Write zero run to buffer
  static void _writeZeroRun(BytesBuilder buffer, int runLength) {
    buffer.addByte(_tagZeroRun);
    _writeVarint(buffer, runLength);
  }
  
  // Helper: Convert HandSelection to side bit
  static int _handToSideBit(HandSelection hand) {
    switch (hand) {
      case HandSelection.left:
        return 0;
      case HandSelection.right:
        return 1;
      case HandSelection.none:
        return 0; // Default to left for none
    }
  }
  
  // Helper: Convert side bit to HandSelection
  static HandSelection _sideBitToHand(int sideBit) {
    return sideBit == 0 ? HandSelection.left : HandSelection.right;
  }
  
  // Helper: Count zero runs in data
  static int _countRuns(List<double> data) {
    int runs = 0;
    bool inZeroRun = false;
    
    for (final value in data) {
      if (value == 0.0) {
        if (!inZeroRun) {
          runs++;
          inZeroRun = true;
        }
      } else {
        inZeroRun = false;
      }
    }
    
    return runs;
  }
  
  // ZigZag encoding for signed integers
  static int _zigzagEncode(int value) {
    return value >= 0 ? value * 2 : (-value * 2) - 1;
  }
  
  static int _zigzagDecode(int value) {
    return value % 2 == 0 ? value ~/ 2 : -((value + 1) ~/ 2);
  }
  
  // Variable-length integer encoding
  static void _writeVarint(BytesBuilder buffer, int value) {
    while (value >= 0x80) {
      buffer.addByte((value & 0x7F) | 0x80);
      value >>= 7;
    }
    buffer.addByte(value & 0x7F);
  }
  
  static (int, int) _readVarint(List<int> bytes, int offset) {
    if (offset >= bytes.length) {
      return (0, offset);
    }
    
    int value = 0;
    int shift = 0;
    int currentOffset = offset;
    
    while (currentOffset < bytes.length) {
      final byte = bytes[currentOffset];
      value |= (byte & 0x7F) << shift;
      currentOffset++;
      
      if ((byte & 0x80) == 0) break;
      shift += 7;
      
      if (shift >= 64) { // Prevent infinite loops
        throw Exception('Varint decoding error: value too large at offset $offset');
      }
    }
    
    
    return (value, currentOffset);
  }
}