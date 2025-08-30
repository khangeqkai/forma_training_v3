import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../domain/entities/training_event_entity.dart';
import '../../../../core/services/zstd_compression_service.dart';

/// Endurance-specific dual-stream compression service implementing the final design:
/// 🧩 Final Design: Dual-Stream Event System with Single Binary Output
/// 
/// Efficiently records 60Hz weight + side data + rep-level events with ultra-compact storage.
/// - Main Data Stream: RLE + delta + zigzag + varint compressed sensor data
/// - Event Stream: Sparse endurance rep events with precise timing
/// - Single Binary Output: [4-byte length][Main Data][Event Data] → zstd → Base64
/// 
/// Event Mapping:
/// - rep_start → 000 (0): User enters target zone during PULL phase
/// - rep_success → 001 (1): User completes hold duration and releases below 5kg (SUCCESS_DOWN → COMPLETE)
/// - rep_failed → 010 (2): User releases below 5kg after failing (either grace period expired or never reached target)
/// - rep_skip → 011 (3): User presses skip button during active pull/hold phase
/// - rep_rest_skip → 100 (4): User skips during "RH/LH IN X seconds" rest period
/// - set_rest_skip → 101 (5): User skips during "REST X seconds" between sets
class EnduranceDualStreamCompressionService {
  static const double _forceThreshold = 5.0; // kg - below this treated as rest (0)
  
  /// Compress endurance session data using dual-stream algorithm
  static Future<Uint8List?> compress({
    required List<(double, HandSelection)> forceData,
    required List<TrainingEventEntity> events,
  }) async {
    try {
      if (forceData.isEmpty) {
        debugPrint('❌ [EnduranceDualStream] No force data to compress');
        return null;
      }
      
      debugPrint('🚀 [EnduranceDualStream] Starting compression of ${forceData.length} samples + ${events.length} events');
      
      // Step 1: Encode Main Data Stream (Weight + Side)
      final mainDataBytes = _encodeMainDataStream(forceData);
      debugPrint('📊 [EnduranceDualStream] Main data stream: ${mainDataBytes.length} bytes');
      
      // Step 2: Encode Event Stream (Rep Events)
      final eventDataBytes = _encodeEventStream(events);
      debugPrint('📊 [EnduranceDualStream] Event data stream: ${eventDataBytes.length} bytes');
      
      // Step 3: Combine into Single Physical Stream
      final combinedBytes = _combineStreams(mainDataBytes, eventDataBytes);
      debugPrint('📊 [EnduranceDualStream] Combined stream: ${combinedBytes.length} bytes');
      
      // Step 4: Final Compression & Encoding
      final compressedBytes = await ZstdCompressionService.compressTemporalBlob(combinedBytes);
      if (compressedBytes == null) {
        debugPrint('❌ [EnduranceDualStream] Final compression failed');
        return null;
      }
      
      final compressionRatio = (combinedBytes.length / compressedBytes.length);
      debugPrint('🗜️ [EnduranceDualStream] Final compression: ${combinedBytes.length} → ${compressedBytes.length} bytes (${compressionRatio.toStringAsFixed(1)}x)');
      
      return compressedBytes;
    } catch (e, stackTrace) {
      debugPrint('❌ [EnduranceDualStream] Compression failed: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }
  
  /// Step 1: Encode Main Data Stream using RLE + Delta + Zigzag + Varint
  static Uint8List _encodeMainDataStream(List<(double, HandSelection)> forceData) {
    final List<int> bytes = [];
    
    int runLength = 0;
    int lastQuantizedForce = 0;
    bool inZeroRun = false;
    
    for (int i = 0; i < forceData.length; i++) {
      final (force, hand) = forceData[i];
      
      // Quantize: weight_kg × 10 → integer, clamp < 5kg to 0 (rest periods)
      final quantizedForce = force < _forceThreshold ? 0 : (force * 10).round();
      
      if (quantizedForce == 0) {
        // Handle zero values with RLE
        if (!inZeroRun) {
          // End any active data and start zero run
          inZeroRun = true;
          runLength = 1;
        } else {
          runLength++;
        }
      } else {
        // Handle non-zero values
        if (inZeroRun) {
          // End zero run and write RLE
          bytes.add(0x00); // RLE marker
          _writeVarint(bytes, runLength);
          inZeroRun = false;
          runLength = 0;
        }
        
        // Calculate delta
        final delta = quantizedForce - lastQuantizedForce;
        lastQuantizedForce = quantizedForce;
        
        // Apply zigzag encoding to delta
        final zigzagDelta = _zigzagEncode(delta);
        
        // Pack: (zigzag(delta) << 1) | side_bit
        final sideBit = hand == HandSelection.right ? 1 : 0; // 0=Left, 1=Right
        final packed = (zigzagDelta << 1) | sideBit;
        
        // Write active sample
        bytes.add(0x01); // Active marker
        _writeVarint(bytes, packed);
      }
    }
    
    // Handle final zero run if needed
    if (inZeroRun && runLength > 0) {
      bytes.add(0x00); // RLE marker
      _writeVarint(bytes, runLength);
    }
    
    return Uint8List.fromList(bytes);
  }
  
  /// Step 2: Encode Event Stream using delta sample indices + event codes
  static Uint8List _encodeEventStream(List<TrainingEventEntity> events) {
    final List<int> bytes = [];
    
    if (events.isEmpty) {
      return Uint8List(0);
    }
    
    int lastEventSample = 0;
    
    for (final event in events) {
      // Map TrainingEventEntity ID to 3-bit event code
      final eventCode = _mapEventIdToCode(event.eventId);
      if (eventCode == null) {
        debugPrint('⚠️ [EnduranceDualStream] Skipping unmapped event ID: ${event.eventId}');
        continue;
      }
      
      // Calculate delta from last event
      final delta = event.sampleIndex - lastEventSample;
      lastEventSample = event.sampleIndex;
      
      // Pack: (delta << 3) | event_code (using 3 bits for event code)
      final encoded = (delta << 3) | eventCode;
      
      // Write as varint
      _writeVarint(bytes, encoded);
      
      debugPrint('📍 [EnduranceDualStream] Event ${event.eventId}→$eventCode at sample ${event.sampleIndex} (delta=$delta)');
    }
    
    return Uint8List.fromList(bytes);
  }
  
  /// Step 3: Combine streams into single physical stream
  static Uint8List _combineStreams(Uint8List mainData, Uint8List eventData) {
    final List<int> combined = [];
    
    // Write 4-byte length prefix (main data stream length)
    final lengthBytes = ByteData(4);
    lengthBytes.setUint32(0, mainData.length, Endian.little);
    combined.addAll(lengthBytes.buffer.asUint8List());
    
    // Write main data stream
    combined.addAll(mainData);
    
    // Write event data stream
    combined.addAll(eventData);
    
    return Uint8List.fromList(combined);
  }
  
  /// Map TrainingEventEntity ID to 3-bit event code for endurance training
  static int? _mapEventIdToCode(int eventId) {
    switch (eventId) {
      case 12: return 0; // ENDURANCE_REP_START → rep_start
      case 13: return 1; // ENDURANCE_REP_SUCCESS → rep_success  
      case 14: return 2; // ENDURANCE_REP_FAILED → rep_failed
      case 15: return 3; // ENDURANCE_REP_SKIP → rep_skip
      case 16: return 4; // ENDURANCE_REP_REST_SKIP → rep_rest_skip
      case 17: return 5; // ENDURANCE_SET_REST_SKIP → set_rest_skip
      default: 
        // Skip non-endurance events (they're not rep-level events)
        return null;
    }
  }
  
  /// Apply zigzag encoding to signed integer
  static int _zigzagEncode(int value) {
    return (value << 1) ^ (value >> 31);
  }
  
  /// Write variable-length integer (LEB128)
  static void _writeVarint(List<int> bytes, int value) {
    while (value >= 0x80) {
      bytes.add((value & 0x7F) | 0x80);
      value >>= 7;
    }
    bytes.add(value & 0x7F);
  }
  
  // Note: Decode methods will be added when decompression functionality is needed
  
  /// Analyze compression potential for endurance session
  static Map<String, dynamic> analyzeCompressionPotential({
    required List<(double, HandSelection)> forceData,
    required List<TrainingEventEntity> events,
  }) {
    if (forceData.isEmpty) {
      return {
        'canAnalyze': false,
        'reason': 'No force data',
      };
    }
    
    // Analyze force data patterns
    int zeroCount = 0;
    int handSwitches = 0;
    HandSelection? lastHand;
    
    final forces = <double>[];
    
    for (final (force, hand) in forceData) {
      forces.add(force);
      
      if (force < _forceThreshold) {
        zeroCount++;
      }
      
      if (lastHand != null && lastHand != hand) {
        handSwitches++;
      }
      lastHand = hand;
    }
    
    final zeroPercentage = (100 * zeroCount / forceData.length).toStringAsFixed(1);
    final activeSamples = forceData.length - zeroCount;
    
    // Analyze events
    final eventsByType = <String, int>{};
    int enduranceEvents = 0;
    
    for (final event in events) {
      final eventName = TrainingEventRegistry.getEventType(event.eventId)?.name ?? 'Unknown';
      eventsByType[eventName] = (eventsByType[eventName] ?? 0) + 1;
      
      if (_mapEventIdToCode(event.eventId) != null) {
        enduranceEvents++;
      }
    }
    
    // Estimate compression ratio
    final estimatedMainBytes = activeSamples * 2.5; // Delta + side packing + varint overhead
    final estimatedEventBytes = enduranceEvents * 3.0; // Sample delta + event code + varint
    final estimatedTotal = estimatedMainBytes + estimatedEventBytes + 4; // +4 for length prefix
    final originalSize = forceData.length * 8; // 8 bytes per sample (double + enum)
    final compressionFactor = originalSize / estimatedTotal;
    
    return {
      'canAnalyze': true,
      'totalSamples': forceData.length,
      'activeSamples': activeSamples,
      'zeroPercentage': '$zeroPercentage%',
      'handSwitches': handSwitches,
      'totalEvents': events.length,
      'enduranceEvents': enduranceEvents,
      'eventsByType': eventsByType,
      'estimatedCompressedSize': '${estimatedTotal.round()} bytes',
      'originalSize': '$originalSize bytes', 
      'compressionFactor': '${compressionFactor.toStringAsFixed(1)}x',
      'compressionAlgorithm': 'Endurance Dual-Stream (RLE+Delta+ZigZag+Varint)',
    };
  }
  
  /// Preview endurance-specific compression stats
  static Map<String, dynamic> previewEnduranceCompression({
    required List<(double, HandSelection)> forceData,
    required List<TrainingEventEntity> events,
  }) {
    final analysis = analyzeCompressionPotential(
      forceData: forceData,
      events: events,
    );
    
    if (!analysis['canAnalyze']) {
      return analysis;
    }
    
    // Calculate expected rest periods vs active periods
    final restPeriods = <int>[];
    int currentRest = 0;
    bool inRest = false;
    
    for (final (force, _) in forceData) {
      if (force < _forceThreshold) {
        if (!inRest) {
          inRest = true;
          currentRest = 1;
        } else {
          currentRest++;
        }
      } else {
        if (inRest) {
          restPeriods.add(currentRest);
          inRest = false;
          currentRest = 0;
        }
      }
    }
    
    // Add final rest period
    if (inRest && currentRest > 0) {
      restPeriods.add(currentRest);
    }
    
    return {
      ...analysis,
      'restPeriods': restPeriods.length,
      'averageRestLength': restPeriods.isNotEmpty 
          ? '${(restPeriods.reduce((a, b) => a + b) / restPeriods.length).toStringAsFixed(1)} samples'
          : '0 samples',
      'longestRest': restPeriods.isNotEmpty 
          ? '${restPeriods.reduce((a, b) => a > b ? a : b)} samples'
          : '0 samples',
      'enduranceSpecific': {
        'repStartEvents': events.where((e) => e.eventId == 12).length,
        'repSuccessEvents': events.where((e) => e.eventId == 13).length, 
        'repFailedEvents': events.where((e) => e.eventId == 14).length,
        'repSkipEvents': events.where((e) => e.eventId == 15).length,
        'repRestSkipEvents': events.where((e) => e.eventId == 16).length,
        'setRestSkipEvents': events.where((e) => e.eventId == 17).length,
      },
    };
  }
}