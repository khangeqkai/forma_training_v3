import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';

/// Dual-stream compression service for temporal training data
/// Separates weight deltas and side changes for optimal compression
class DualStreamCompressionService {
  
  /// Compress temporal data using dual-stream algorithm
  static Future<Uint8List?> compress(List<(double, HandSelection)> samples) async {
    if (samples.isEmpty) {
      return null;
    }
    
    try {
      // Step 1: Separate into dual streams
      final (weightDeltas, sideFlags) = _separateStreams(samples);
      
      // Step 2: Encode weight deltas with zigzag + varint
      final weightBytes = _encodeWeightDeltas(weightDeltas);
      
      // Step 3: Bit-pack side flags
      final sideBytes = _encodeSideFlags(samples.map((s) => s.$2).toList());
      
      // Step 4: Merge streams into single byte array
      final mergedBytes = _mergeStreams(samples.length, weightBytes, sideBytes);
      
      // Step 5: Apply final zstd compression
      final compressed = gzip.encode(mergedBytes);
      
      debugPrint('🗜️ [DualStream] Compressed ${samples.length} samples: '
          '${mergedBytes.length}→${compressed.length} bytes '
          '(${(100 * compressed.length / mergedBytes.length).toStringAsFixed(1)}% ratio)');
      
      return Uint8List.fromList(compressed);
    } catch (e) {
      debugPrint('❌ [DualStream] Compression error: $e');
      return null;
    }
  }
  
  /// Decompress temporal data with rest period support
  static Future<List<(DateTime, HandSelection, double)>> decompress(
    Uint8List? blob,
    DateTime sessionStart,
  ) async {
    if (blob == null || blob.isEmpty) {
      return [];
    }
    
    try {
      // Step 1: Decompress zstd
      final decompressed = Uint8List.fromList(gzip.decode(blob));
      
      // Step 2: Split merged streams
      final (sampleCount, weightBytes, sideBytes) = _splitStreams(decompressed);
      
      // Step 3: Decode weight deltas
      final weights = _decodeWeightDeltas(weightBytes);
      
      // Step 4: Decode side flags
      final sides = _decodeSideFlags(sideBytes, sampleCount);
      
      // Step 5: Reconstruct with timestamps and rest periods
      final result = <(DateTime, HandSelection, double)>[];
      DateTime currentTime = sessionStart;
      
      for (int i = 0; i < sampleCount; i++) {
        final force = weights[i];
        final hand = sides[i];
        
        // Check for rest period markers (-127)
        if (force == -127.0) {
          if (i + 2 < sampleCount && weights[i + 2] == -127.0) {
            // Found rest period: -127, duration, -127
            final restDurationSeconds = weights[i + 1].toInt();
            
            debugPrint('📊 [Enhanced] Detected rest period: ${restDurationSeconds}s at sample $i');
            
            // Skip the rest period samples (don't add to result)
            // Advance timestamp by rest duration
            currentTime = currentTime.add(Duration(seconds: restDurationSeconds));
            
            // Skip the duration and end marker samples
            i += 2;
            continue;
          }
        }
        
        // Regular force sample - add to result
        result.add((currentTime, hand, force));
        
        // Advance timestamp by normal 60Hz interval (16.67ms)
        currentTime = currentTime.add(Duration(milliseconds: (16.67).round()));
      }
      
      debugPrint('📊 [Enhanced] Decompressed ${result.length} force samples with rest periods processed');
      return result;
    } catch (e) {
      debugPrint('❌ [Enhanced] Decompression error: $e');
      return [];
    }
  }
  
  /// Separate samples into weight and side streams
  static (List<double>, List<HandSelection>) _separateStreams(List<(double, HandSelection)> samples) {
    final weights = <double>[];
    final sides = <HandSelection>[];
    
    for (final sample in samples) {
      weights.add(sample.$1);
      sides.add(sample.$2);
    }
    
    return (weights, sides);
  }
  
  /// Encode weight deltas using zigzag + varint encoding
  static Uint8List _encodeWeightDeltas(List<double> weights) {
    if (weights.isEmpty) return Uint8List(0);
    
    final buffer = BytesBuilder();
    
    // First value is absolute baseline (×10 to convert double→int for varint)
    final baseline = (weights[0] * 10).round();
    _writeVarint(buffer, _zigzagEncode(baseline));
    
    // Subsequent values are deltas (×10 to convert double→int for varint)
    for (int i = 1; i < weights.length; i++) {
      final delta = ((weights[i] - weights[i-1]) * 10).round();
      _writeVarint(buffer, _zigzagEncode(delta));
    }
    
    return buffer.toBytes();
  }
  
  /// Decode weight deltas from zigzag + varint encoding
  static List<double> _decodeWeightDeltas(Uint8List bytes) {
    if (bytes.isEmpty) return [];
    
    final weights = <double>[];
    int offset = 0;
    
    // Read baseline (÷10 to convert int→double from varint storage)
    final (baseline, newOffset) = _readVarint(bytes, offset);
    offset = newOffset;
    double currentWeight = _zigzagDecode(baseline) / 10.0;
    // Ensure precise 1 decimal place representation from the start
    currentWeight = double.parse(currentWeight.toStringAsFixed(1));
    weights.add(currentWeight);
    
    // Read deltas and reconstruct absolute values (÷10 to convert int→double)
    while (offset < bytes.length) {
      final (deltaEncoded, nextOffset) = _readVarint(bytes, offset);
      offset = nextOffset;
      final delta = _zigzagDecode(deltaEncoded) / 10.0;
      currentWeight += delta;
      // Ensure precise 1 decimal place representation
      currentWeight = double.parse(currentWeight.toStringAsFixed(1));
      weights.add(currentWeight);
    }
    
    return weights;
  }
  
  /// Encode side flags using bit-packing
  static Uint8List _encodeSideFlags(List<HandSelection> sides) {
    if (sides.isEmpty) return Uint8List(0);
    
    final buffer = BytesBuilder();
    
    // Store initial side (1 byte: 0=Left, 1=Right, 2=None)
    final initialSide = sides[0] == HandSelection.left ? 0 : 
                       sides[0] == HandSelection.right ? 1 : 2;
    buffer.addByte(initialSide);
    
    // Generate change flags (1 bit per change)
    final changeFlags = <bool>[];
    for (int i = 1; i < sides.length; i++) {
      changeFlags.add(sides[i] != sides[i-1]);
    }
    
    // Pack change flags into bytes
    if (changeFlags.isNotEmpty) {
      final packedBytes = _packBits(changeFlags);
      buffer.add(packedBytes);
    }
    
    return buffer.toBytes();
  }
  
  /// Decode side flags from bit-packing
  static List<HandSelection> _decodeSideFlags(Uint8List bytes, int sampleCount) {
    if (bytes.isEmpty || sampleCount == 0) return [];
    
    final sides = <HandSelection>[];
    
    // Read initial side
    final initialSideIndex = bytes[0];
    final initialSide = initialSideIndex == 0 ? HandSelection.left :
                       initialSideIndex == 1 ? HandSelection.right : 
                       HandSelection.none;
    sides.add(initialSide);
    
    if (sampleCount == 1) return sides;
    
    // Unpack change flags
    final changeBytes = bytes.sublist(1);
    final changeFlags = _unpackBits(changeBytes, sampleCount - 1);
    
    // Reconstruct side sequence
    HandSelection currentSide = initialSide;
    for (int i = 0; i < changeFlags.length && sides.length < sampleCount; i++) {
      if (changeFlags[i]) {
        // Side changed - toggle between left and right (ignore none for changes)
        currentSide = currentSide == HandSelection.left ? 
                     HandSelection.right : HandSelection.left;
      }
      sides.add(currentSide);
    }
    
    return sides;
  }
  
  /// Merge streams into single byte array
  static Uint8List _mergeStreams(int sampleCount, Uint8List weightBytes, Uint8List sideBytes) {
    final buffer = BytesBuilder();
    
    // Header: sample count (4 bytes, little endian)
    final countBytes = ByteData(4);
    countBytes.setUint32(0, sampleCount, Endian.little);
    buffer.add(countBytes.buffer.asUint8List());
    
    // Side data length (4 bytes) + side data
    final sideLengthBytes = ByteData(4);
    sideLengthBytes.setUint32(0, sideBytes.length, Endian.little);
    buffer.add(sideLengthBytes.buffer.asUint8List());
    buffer.add(sideBytes);
    
    // Weight data (remaining bytes)
    buffer.add(weightBytes);
    
    return buffer.toBytes();
  }
  
  /// Split merged streams back into components
  static (int, Uint8List, Uint8List) _splitStreams(Uint8List mergedBytes) {
    final data = ByteData.sublistView(mergedBytes);
    
    // Read sample count (4 bytes)
    final sampleCount = data.getUint32(0, Endian.little);
    
    // Read side data length and extract side data
    final sideLength = data.getUint32(4, Endian.little);
    final sideBytes = mergedBytes.sublist(8, 8 + sideLength);
    
    // Extract weight data (remaining bytes)
    final weightBytes = mergedBytes.sublist(8 + sideLength);
    
    return (sampleCount, weightBytes, sideBytes);
  }
  
  /// Zigzag encode signed integer to unsigned (public for testing)
  static int _zigzagEncode(int value) {
    if (value >= 0) {
      return value * 2;
    } else {
      return (-value * 2) - 1;
    }
  }
  
  /// Zigzag decode unsigned integer to signed
  static int _zigzagDecode(int value) {
    if (value % 2 == 0) {
      return value ~/ 2; // Positive number
    } else {
      return -((value + 1) ~/ 2); // Negative number
    }
  }
  
  /// Write varint (variable-length integer) to buffer
  static void _writeVarint(BytesBuilder buffer, int value) {
    while (value >= 0x80) {
      buffer.addByte((value & 0x7F) | 0x80);
      value >>= 7;
    }
    buffer.addByte(value & 0x7F);
  }
  
  /// Read varint from bytes starting at offset
  static (int, int) _readVarint(Uint8List bytes, int offset) {
    int value = 0;
    int shift = 0;
    int currentOffset = offset;
    
    while (currentOffset < bytes.length) {
      final byte = bytes[currentOffset];
      value |= (byte & 0x7F) << shift;
      currentOffset++;
      
      if ((byte & 0x80) == 0) {
        break;
      }
      shift += 7;
    }
    
    return (value, currentOffset);
  }
  
  /// Pack boolean flags into bytes
  static Uint8List _packBits(List<bool> bits) {
    if (bits.isEmpty) return Uint8List(0);
    
    final byteCount = (bits.length + 7) ~/ 8;
    final result = Uint8List(byteCount);
    
    for (int i = 0; i < bits.length; i++) {
      if (bits[i]) {
        final byteIndex = i ~/ 8;
        final bitIndex = i % 8;
        result[byteIndex] |= 1 << bitIndex;
      }
    }
    
    return result;
  }
  
  /// Unpack bytes into boolean flags
  static List<bool> _unpackBits(Uint8List bytes, int bitCount) {
    final result = <bool>[];
    
    for (int i = 0; i < bitCount && i < bytes.length * 8; i++) {
      final byteIndex = i ~/ 8;
      final bitIndex = i % 8;
      final bit = (bytes[byteIndex] >> bitIndex) & 1;
      result.add(bit != 0);
    }
    
    return result;
  }
}