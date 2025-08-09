import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';

/// Service for high-frequency data collection during max pull sessions
/// Implements dual-buffer system with temporal encoding
class HighFrequencyDataCollectionService {
  static const int _bufferSize = 500; // Points per buffer
  static const double _minForceThreshold = 5.0; // Minimum force to record (kg)
  
  // Dual buffer system for temporal data
  List<int> _bufferA = [];
  List<int> _bufferB = [];
  
  // Track which buffer is active
  bool _isBufferAActive = true;
  
  // Store compressed chunks for final assembly
  final List<Uint8List> _compressedChunks = [];
  
  // Track if processing is in progress
  bool _isProcessing = false;
  
  /// Add a data point to the collection
  /// Returns true if the data was collected
  bool addDataPoint(double force, HandSelection hand) {
    // Filter: only collect if force exceeds threshold and hand is selected
    if (force <= _minForceThreshold || hand == HandSelection.none) {
      return false;
    }
    
    // Encode the data point based on hand selection
    final encodedValue = _encodeTemporalValue(force, hand);
    
    // Add to active buffer
    final activeBuffer = _isBufferAActive ? _bufferA : _bufferB;
    activeBuffer.add(encodedValue);
    
    // Check if buffer is full
    if (activeBuffer.length >= _bufferSize) {
      _swapBuffers();
    }
    
    return true;
  }
  
  /// Encode force value with hand selection
  /// Positive values for left hand, negative for right hand
  int _encodeTemporalValue(double force, HandSelection hand) {
    final int16Value = (force * 10).round(); // Convert to 0.1kg precision
    
    if (hand == HandSelection.left) {
      return int16Value; // Positive for left hand
    } else if (hand == HandSelection.right) {
      return -int16Value; // Negative for right hand
    }
    
    throw ArgumentError('Invalid hand selection for encoding');
  }
  
  /// Decode temporal value back to hand selection and force
  static (HandSelection, double) decodeTemporalValue(int encoded) {
    if (encoded > 0) {
      return (HandSelection.left, encoded / 10.0);
    } else if (encoded < 0) {
      return (HandSelection.right, -encoded / 10.0);
    }
    throw ArgumentError('Invalid encoded value: 0');
  }
  
  /// Swap buffers when active buffer is full
  void _swapBuffers() {
    if (_isProcessing) {
      debugPrint('⚠️ [HFDataCollection] Cannot swap buffers - processing in progress');
      return;
    }
    
    // Mark current buffer for processing
    final fullBuffer = _isBufferAActive ? _bufferA : _bufferB;
    
    // Switch active buffer
    _isBufferAActive = !_isBufferAActive;
    
    // Process full buffer asynchronously
    _processBuffer(fullBuffer);
    
    // Clear the newly active buffer
    if (_isBufferAActive) {
      _bufferA = [];
    } else {
      _bufferB = [];
    }
    
    debugPrint('🔄 [HFDataCollection] Buffer swap complete. '
        'Processed ${fullBuffer.length} points, '
        'Active: ${_isBufferAActive ? "A" : "B"}');
  }
  
  /// Process a full buffer: convert to Int16 and compress
  Future<void> _processBuffer(List<int> buffer) async {
    if (buffer.isEmpty) return;
    
    _isProcessing = true;
    
    try {
      // Convert to Int16 array (ByteData)
      final byteData = ByteData(buffer.length * 2); // 2 bytes per Int16
      for (int i = 0; i < buffer.length; i++) {
        byteData.setInt16(i * 2, buffer[i], Endian.little);
      }
      
      // Convert to Uint8List for compression
      final uint8Buffer = byteData.buffer.asUint8List();
      
      // Apply gzip compression
      final compressed = gzip.encode(uint8Buffer);
      
      // Store compressed chunk
      _compressedChunks.add(Uint8List.fromList(compressed));
      
      debugPrint('🗜️ [HFDataCollection] Compressed ${buffer.length} points '
          'from ${uint8Buffer.length} bytes to ${compressed.length} bytes '
          '(${(100 * compressed.length / uint8Buffer.length).toStringAsFixed(1)}% ratio)');
    } catch (e) {
      debugPrint('❌ [HFDataCollection] Error processing buffer: $e');
    } finally {
      _isProcessing = false;
    }
  }
  
  /// Flush any remaining data and get final compressed blob
  Future<Uint8List?> getFinalCompressedData() async {
    // Flush active buffer if it has data
    final activeBuffer = _isBufferAActive ? _bufferA : _bufferB;
    if (activeBuffer.isNotEmpty) {
      await _processBuffer(activeBuffer);
      if (_isBufferAActive) {
        _bufferA = [];
      } else {
        _bufferB = [];
      }
    }
    
    // If no data collected, return null
    if (_compressedChunks.isEmpty) {
      return null;
    }
    
    // Decompress all chunks to combine them
    final List<int> allData = [];
    for (final chunk in _compressedChunks) {
      final decompressed = gzip.decode(chunk);
      final byteData = ByteData.sublistView(Uint8List.fromList(decompressed));
      for (int i = 0; i < byteData.lengthInBytes ~/ 2; i++) {
        allData.add(byteData.getInt16(i * 2, Endian.little));
      }
    }
    
    // Re-encode all data as single Int16 array
    final finalByteData = ByteData(allData.length * 2);
    for (int i = 0; i < allData.length; i++) {
      finalByteData.setInt16(i * 2, allData[i], Endian.little);
    }
    
    // Final compression
    final finalCompressed = gzip.encode(finalByteData.buffer.asUint8List());
    
    debugPrint('📦 [HFDataCollection] Final compression: '
        '${allData.length} points, '
        '${finalByteData.lengthInBytes} bytes raw, '
        '${finalCompressed.length} bytes compressed '
        '(${(100 * finalCompressed.length / finalByteData.lengthInBytes).toStringAsFixed(1)}% ratio)');
    
    return Uint8List.fromList(finalCompressed);
  }
  
  /// Decompress temporal data blob for analysis
  static List<(DateTime, HandSelection, double)> decompressTemporalData(
    Uint8List? blob,
    DateTime sessionStart,
  ) {
    if (blob == null || blob.isEmpty) {
      return [];
    }
    
    try {
      // Decompress the blob
      final decompressed = gzip.decode(blob);
      final byteData = ByteData.sublistView(Uint8List.fromList(decompressed));
      
      // Extract Int16 values
      final List<(DateTime, HandSelection, double)> result = [];
      final int pointCount = byteData.lengthInBytes ~/ 2;
      
      for (int i = 0; i < pointCount; i++) {
        final encodedValue = byteData.getInt16(i * 2, Endian.little);
        final (hand, force) = decodeTemporalValue(encodedValue);
        
        // Calculate timestamp (60Hz = 16.67ms per sample)
        final timestamp = sessionStart.add(Duration(milliseconds: (i * 16.67).round()));
        
        result.add((timestamp, hand, force));
      }
      
      debugPrint('📊 [HFDataCollection] Decompressed ${result.length} data points');
      return result;
    } catch (e) {
      debugPrint('❌ [HFDataCollection] Error decompressing data: $e');
      return [];
    }
  }
  
  /// Reset the service for a new session
  void reset() {
    _bufferA.clear();
    _bufferB.clear();
    _compressedChunks.clear();
    _isBufferAActive = true;
    _isProcessing = false;
    
    debugPrint('🔄 [HFDataCollection] Service reset for new session');
  }
  
  /// Get current statistics for debugging
  Map<String, dynamic> getStatistics() {
    final activeBuffer = _isBufferAActive ? _bufferA : _bufferB;
    final inactiveBuffer = _isBufferAActive ? _bufferB : _bufferA;
    
    return {
      'activeBuffer': _isBufferAActive ? 'A' : 'B',
      'activeBufferSize': activeBuffer.length,
      'inactiveBufferSize': inactiveBuffer.length,
      'compressedChunks': _compressedChunks.length,
      'isProcessing': _isProcessing,
      'totalPointsCollected': activeBuffer.length + 
          (_compressedChunks.length * _bufferSize),
    };
  }
}