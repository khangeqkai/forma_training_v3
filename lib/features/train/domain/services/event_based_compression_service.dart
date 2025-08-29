import 'dart:typed_data';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../entities/training_event_entity.dart';
import '../entities/event_based_training_timeline_entity.dart';
import '../../../device/domain/entities/training_session_entity.dart';

/// Enhanced dual-stream compression with event-based algorithm
/// Implements the comprehensive event-based dual-stream compression algorithm
/// from the comprehensive_algo.md specification
class EventBasedCompressionService {
  
  /// Compress training data using event-based dual-stream algorithm
  /// Stream 1: Force deltas with zigzag + varint encoding
  /// Stream 2: Training events with registry IDs and payload encoding
  static Future<Uint8List?> compress({
    required List<(double, HandSelection)> forceData,
    required List<TrainingEventEntity> events,
  }) async {
    if (forceData.isEmpty) {
      return null;
    }
    
    try {
      // Phase 1: Validate all events
      if (!_validateEvents(events)) {
        debugPrint('❌ [EventCompression] Event validation failed');
        return null;
      }
      
      // Phase 2: Separate into dual streams
      final forceStream = _buildForceStream(forceData);
      final eventStream = _buildEventStream(events);
      
      // Phase 3: Construct binary stream with header
      final binaryStream = _constructBinaryStream(
        sampleCount: forceData.length,
        eventData: eventStream,
        forceData: forceStream,
      );
      
      // Phase 4: Apply final GZIP compression
      final compressed = gzip.encode(binaryStream);
      final base64Encoded = base64Encode(compressed);
      
      debugPrint('🗜️ [EventCompression] Compressed ${forceData.length} samples + ${events.length} events: '
          '${binaryStream.length}→${compressed.length} bytes '
          '(${(100 * compressed.length / binaryStream.length).toStringAsFixed(1)}% ratio)');
      
      return Uint8List.fromList(base64.decode(base64Encoded)); // Return as compressed binary
    } catch (e) {
      debugPrint('❌ [EventCompression] Compression error: $e');
      return null;
    }
  }
  
  /// Decompress event-based compressed data for analytics
  static Future<EventBasedTrainingTimeline?> decompress({
    required Uint8List? compressedData,
    required DateTime sessionStartTime,
  }) async {
    if (compressedData == null || compressedData.isEmpty) {
      return null;
    }
    
    try {
      // Phase 1: Base64 decode and GZIP decompress
      final base64Encoded = base64Encode(compressedData);
      final gzipData = base64.decode(base64Encoded);
      final binaryStream = Uint8List.fromList(gzip.decode(gzipData));
      
      // Phase 2: Parse binary stream header
      final header = _parseBinaryStreamHeader(binaryStream);
      if (header == null) {
        debugPrint('❌ [EventDecompression] Invalid header');
        return null;
      }
      
      // Phase 3: Split streams
      final streams = _splitBinaryStreams(binaryStream, header);
      if (streams == null) {
        debugPrint('❌ [EventDecompression] Stream splitting failed');
        return null;
      }
      
      // Phase 4: Decompress streams
      final forceData = _decompressForceStream(streams.forceData);
      final events = _decompressEventStream(streams.eventData);
      
      // Phase 5: Reconstruct timeline with events
      final timeline = _reconstructTimeline(
        forceData: forceData,
        events: events,
        sessionStartTime: sessionStartTime,
        sampleCount: header.sampleCount,
      );
      
      debugPrint('📊 [EventDecompression] Reconstructed ${forceData.length} samples + ${events.length} events');
      
      return timeline;
    } catch (e) {
      debugPrint('❌ [EventDecompression] Decompression error: $e');
      return null;
    }
  }
  
  /// Build force stream with baseline + zigzag encoded deltas
  static Uint8List _buildForceStream(List<(double, HandSelection)> forceData) {
    final buffer = BytesBuilder();
    
    if (forceData.isEmpty) return buffer.toBytes();
    
    // Baseline: First absolute force value (×10 for integer representation)
    final baseline = (forceData[0].$1 * 10).round();
    _writeVarint(buffer, _zigzagEncode(baseline));
    
    // Delta sequence: Subsequent force differences
    for (int i = 1; i < forceData.length; i++) {
      final delta = ((forceData[i].$1 - forceData[i-1].$1) * 10).round();
      _writeVarint(buffer, _zigzagEncode(delta));
    }
    
    return buffer.toBytes();
  }
  
  /// Build event stream with sample indices, event IDs, and payloads
  static Uint8List _buildEventStream(List<TrainingEventEntity> events) {
    final buffer = BytesBuilder();
    
    for (final event in events) {
      // Sample index as varint
      _writeVarint(buffer, event.sampleIndex);
      
      // Event ID as varint  
      _writeVarint(buffer, event.eventId);
      
      // Payload as varint (if event requires payload)
      final eventType = TrainingEventRegistry.getEventType(event.eventId);
      if (eventType?.requiresPayload == true && event.payload != null) {
        _writeVarint(buffer, event.payload!);
      }
    }
    
    return buffer.toBytes();
  }
  
  /// Construct binary stream with header structure
  static Uint8List _constructBinaryStream({
    required int sampleCount,
    required Uint8List eventData,
    required Uint8List forceData,
  }) {
    final buffer = BytesBuilder();
    
    // Header: sample count (4 bytes little-endian)
    final sampleCountBytes = ByteData(4);
    sampleCountBytes.setUint32(0, sampleCount, Endian.little);
    buffer.add(sampleCountBytes.buffer.asUint8List());
    
    // Header: event data length (4 bytes little-endian)
    final eventDataLengthBytes = ByteData(4);
    eventDataLengthBytes.setUint32(0, eventData.length, Endian.little);
    buffer.add(eventDataLengthBytes.buffer.asUint8List());
    
    // Event data section
    buffer.add(eventData);
    
    // Force data section
    buffer.add(forceData);
    
    return buffer.toBytes();
  }
  
  /// Parse binary stream header
  static _BinaryStreamHeader? _parseBinaryStreamHeader(Uint8List binaryStream) {
    if (binaryStream.length < 8) return null; // Need at least 8 bytes for header
    
    final data = ByteData.sublistView(binaryStream);
    final sampleCount = data.getUint32(0, Endian.little);
    final eventDataLength = data.getUint32(4, Endian.little);
    
    // Validate header consistency
    if (sampleCount == 0 || eventDataLength < 0) return null;
    if (8 + eventDataLength > binaryStream.length) return null; // Not enough data
    
    return _BinaryStreamHeader(
      sampleCount: sampleCount,
      eventDataLength: eventDataLength,
    );
  }
  
  /// Split binary streams back into components
  static _SplitStreams? _splitBinaryStreams(Uint8List binaryStream, _BinaryStreamHeader header) {
    try {
      // Event data section
      const eventDataStart = 8; // After header
      final eventDataEnd = eventDataStart + header.eventDataLength;
      final eventData = binaryStream.sublist(eventDataStart, eventDataEnd);
      
      // Force data section
      final forceData = binaryStream.sublist(eventDataEnd);
      
      return _SplitStreams(eventData: eventData, forceData: forceData);
    } catch (e) {
      return null;
    }
  }
  
  /// Decompress force stream back to force values
  static List<double> _decompressForceStream(Uint8List forceData) {
    if (forceData.isEmpty) return [];
    
    final forces = <double>[];
    int offset = 0;
    
    // Read baseline force
    final (baselineEncoded, newOffset) = _readVarint(forceData, offset);
    offset = newOffset;
    double currentForce = _zigzagDecode(baselineEncoded) / 10.0;
    currentForce = double.parse(currentForce.toStringAsFixed(1)); // Maintain precision
    forces.add(currentForce);
    
    // Read deltas and reconstruct absolute values
    while (offset < forceData.length) {
      final (deltaEncoded, nextOffset) = _readVarint(forceData, offset);
      offset = nextOffset;
      final delta = _zigzagDecode(deltaEncoded) / 10.0;
      currentForce += delta;
      currentForce = double.parse(currentForce.toStringAsFixed(1)); // Maintain precision
      forces.add(currentForce);
    }
    
    return forces;
  }
  
  /// Decompress event stream back to events
  static List<TrainingEventEntity> _decompressEventStream(Uint8List eventData) {
    if (eventData.isEmpty) return [];
    
    final events = <TrainingEventEntity>[];
    int offset = 0;
    
    while (offset < eventData.length) {
      try {
        // Read sample index
        final (sampleIndex, sampleIndexOffset) = _readVarint(eventData, offset);
        offset = sampleIndexOffset;
        
        // Read event ID
        final (eventId, eventIdOffset) = _readVarint(eventData, offset);
        offset = eventIdOffset;
        
        // Check if event requires payload
        final eventType = TrainingEventRegistry.getEventType(eventId);
        int? payload;
        
        if (eventType?.requiresPayload == true) {
          final (payloadValue, payloadOffset) = _readVarint(eventData, offset);
          offset = payloadOffset;
          payload = payloadValue;
        }
        
        // Validate event before adding
        if (TrainingEventRegistry.isValidEvent(eventId, payload)) {
          events.add(TrainingEventEntity(
            eventId: eventId,
            sampleIndex: sampleIndex,
            payload: payload,
            timestamp: DateTime.now(), // Will be recalculated in timeline reconstruction
          ));
        }
      } catch (e) {
        debugPrint('⚠️ [EventDecompression] Skipped invalid event at offset $offset: $e');
        break; // Stop processing if we hit corruption
      }
    }
    
    return events;
  }
  
  /// Reconstruct complete timeline with events and precise timestamps
  static EventBasedTrainingTimeline _reconstructTimeline({
    required List<double> forceData,
    required List<TrainingEventEntity> events,
    required DateTime sessionStartTime,
    required int sampleCount,
  }) {
    final timelinePoints = <TimelinePoint>[];
    DateTime currentTime = sessionStartTime;
    int eventIndex = 0;
    
    // Process each sample with associated events
    for (int sampleIndex = 0; sampleIndex < forceData.length; sampleIndex++) {
      final force = forceData[sampleIndex];
      final sampleEvents = <TrainingEventEntity>[];
      
      // Collect all events at this sample index
      while (eventIndex < events.length && 
             events[eventIndex].sampleIndex == sampleIndex) {
        final event = events[eventIndex].copyWith(timestamp: currentTime);
        sampleEvents.add(event);
        eventIndex++;
        
        // Handle REST_DURATION events by advancing timeline
        if (event.eventId == 102 && event.payload != null) { // REST_DURATION
          currentTime = currentTime.add(Duration(seconds: event.payload!));
        }
      }
      
      timelinePoints.add(TimelinePoint(
        timestamp: currentTime,
        force: force,
        events: sampleEvents,
        sampleIndex: sampleIndex,
      ));
      
      // Advance timestamp by normal 60Hz interval (16.67ms)
      currentTime = currentTime.add(Duration(milliseconds: (1000 / 60).round()));
    }
    
    return EventBasedTrainingTimeline(
      sessionStartTime: sessionStartTime,
      timelinePoints: timelinePoints,
      totalEvents: events.length,
      totalSamples: forceData.length,
      sessionDuration: timelinePoints.isNotEmpty 
          ? timelinePoints.last.timestamp.difference(sessionStartTime)
          : Duration.zero,
    );
  }
  
  /// Validate all events before compression
  static bool _validateEvents(List<TrainingEventEntity> events) {
    for (final event in events) {
      // Validate event exists in registry
      if (!TrainingEventRegistry.isValidEvent(event.eventId, event.payload)) {
        debugPrint('❌ [EventValidation] Invalid event: ID=${event.eventId}, payload=${event.payload}');
        return false;
      }
      
      // Validate sample index is non-negative
      if (event.sampleIndex < 0) {
        debugPrint('❌ [EventValidation] Invalid sample index: ${event.sampleIndex}');
        return false;
      }
    }
    
    // Events should be sorted by sample index for proper decompression
    for (int i = 1; i < events.length; i++) {
      if (events[i].sampleIndex < events[i-1].sampleIndex) {
        debugPrint('❌ [EventValidation] Events not chronologically ordered');
        return false;
      }
    }
    
    return true;
  }
  
  // Varint and zigzag encoding/decoding methods (same as dual-stream service)
  static int _zigzagEncode(int value) {
    return value >= 0 ? value * 2 : (-value * 2) - 1;
  }
  
  static int _zigzagDecode(int value) {
    return value % 2 == 0 ? value ~/ 2 : -((value + 1) ~/ 2);
  }
  
  static void _writeVarint(BytesBuilder buffer, int value) {
    while (value >= 0x80) {
      buffer.addByte((value & 0x7F) | 0x80);
      value >>= 7;
    }
    buffer.addByte(value & 0x7F);
  }
  
  static (int, int) _readVarint(Uint8List bytes, int offset) {
    int value = 0;
    int shift = 0;
    int currentOffset = offset;
    
    while (currentOffset < bytes.length) {
      final byte = bytes[currentOffset];
      value |= (byte & 0x7F) << shift;
      currentOffset++;
      
      if ((byte & 0x80) == 0) break;
      shift += 7;
    }
    
    return (value, currentOffset);
  }
}

/// Header structure for binary stream
class _BinaryStreamHeader {
  final int sampleCount;
  final int eventDataLength;
  
  const _BinaryStreamHeader({
    required this.sampleCount,
    required this.eventDataLength,
  });
}

/// Split streams container
class _SplitStreams {
  final Uint8List eventData;
  final Uint8List forceData;
  
  const _SplitStreams({
    required this.eventData,
    required this.forceData,
  });
}

// Timeline entities moved to separate file