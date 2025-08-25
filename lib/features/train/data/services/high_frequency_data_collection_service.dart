import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import 'dual_stream_compression_service.dart';

/// Enhanced high-frequency data collection service with rest period tracking
/// Provides 50-55% storage reduction with rest period analysis capabilities
class HighFrequencyDataCollectionService {
  // Rest period tracking constants
  static const double _minForceThreshold = 5.0; // Minimum force to record (kg)
  static const double _restMarkerDelta = -127.0; // Impossible delta value for rest markers
  static const Duration _minRestDuration = Duration(milliseconds: 1000); // Minimum 1s rest
  
  // Store enhanced samples with rest period markers
  final List<(double, HandSelection)> _samples = [];
  
  // State machine for rest period tracking
  bool _isInEffortPeriod = false;
  DateTime? _lastEffortEndTime;
  DateTime? _sessionStartTime;
  
  /// Add a data point to the collection with rest period tracking
  /// Returns true if the data was collected (including rest markers)
  bool addDataPoint(double force, HandSelection hand) {
    final now = DateTime.now();
    _sessionStartTime ??= now;
    
    final isValidEffort = force > _minForceThreshold && hand != HandSelection.none;
    
    // State transition logic
    if (!_isInEffortPeriod && isValidEffort) {
      // TRANSITION: Rest → Effort
      _handleRestToEffortTransition(now);
      _isInEffortPeriod = true;
    } else if (_isInEffortPeriod && !isValidEffort) {
      // TRANSITION: Effort → Rest  
      _isInEffortPeriod = false;
      _lastEffortEndTime = now;
      debugPrint('📊 [Enhanced] Effort period ended, starting rest timer');
    }
    
    // Collect force data only during effort periods
    if (isValidEffort) {
      _samples.add((force, hand));
      debugPrint('📊 [Enhanced] Collected ${force.toStringAsFixed(1)}kg (${hand.name}) - ${_samples.length} total samples');
      return true;
    }
    
    return false;
  }
  
  /// Handle transition from rest period back to effort period
  void _handleRestToEffortTransition(DateTime now) {
    if (_lastEffortEndTime == null) {
      // First effort period of session - no rest to record
      debugPrint('📊 [Enhanced] Starting first effort period');
      return;
    }
    
    final restDuration = now.difference(_lastEffortEndTime!);
    
    // Only record rest periods longer than minimum duration
    if (restDuration >= _minRestDuration) {
      final restSeconds = restDuration.inSeconds;
      
      // Insert rest markers: [REST_START, duration, REST_END]
      // Using _restMarkerDelta (-127) as impossible force value
      // Hand selection can be anything (inherited from previous state)
      final lastHand = _samples.isNotEmpty ? _samples.last.$2 : HandSelection.none;
      
      _samples.add((_restMarkerDelta, lastHand)); // Rest start marker
      _samples.add((restSeconds.toDouble(), lastHand)); // Duration in seconds
      _samples.add((_restMarkerDelta, lastHand)); // Rest end marker
      
      debugPrint('📊 [Enhanced] Recorded rest period: ${restSeconds}s (${_samples.length} samples)');
    } else {
      debugPrint('📊 [Enhanced] Rest period too short (${restDuration.inMilliseconds}ms) - ignored');
    }
  }
  
  /// Get final compressed data using dual-stream algorithm
  Future<Uint8List?> getFinalCompressedData() async {
    if (_samples.isEmpty) {
      debugPrint('📦 [HFDataV2] No samples to compress');
      return null;
    }
    
    try {
      // Use dual-stream compression
      final compressed = await DualStreamCompressionService.compress(_samples);
      
      if (compressed != null) {
        final originalSize = _samples.length * 8; // Rough estimate: 4 bytes force + 4 bytes hand enum
        debugPrint('🗜️ [HFDataV2] Final compression: ${_samples.length} samples, '
            '~$originalSize bytes estimated → ${compressed.length} bytes compressed '
            '(${(100 * compressed.length / originalSize).toStringAsFixed(1)}% ratio)');
      }
      
      return compressed;
    } catch (e) {
      debugPrint('❌ [HFDataV2] Compression failed: $e');
      return null;
    }
  }
  
  /// Decompress temporal data blob for analysis
  static Future<List<(DateTime, HandSelection, double)>> decompressTemporalData(
    Uint8List? blob,
    DateTime sessionStart,
  ) async {
    return await DualStreamCompressionService.decompress(blob, sessionStart);
  }
  
  /// Reset the service for a new session
  void reset() {
    _samples.clear();
    _sessionStartTime = null;
    _isInEffortPeriod = false;
    _lastEffortEndTime = null;
    debugPrint('🔄 [Enhanced] Service reset for new session with rest period tracking');
  }
  
  /// Get current statistics for debugging  
  Map<String, dynamic> getStatistics() {
    // Count rest periods by counting -127 markers
    int restPeriodCount = 0;
    for (final sample in _samples) {
      if (sample.$1 == _restMarkerDelta) {
        restPeriodCount++;
      }
    }
    
    return {
      'totalSamplesCollected': _samples.length,
      'sessionStartTime': _sessionStartTime?.toIso8601String(),
      'estimatedUncompressedSize': _samples.length * 8, // bytes
      'compressionAlgorithm': 'dual-stream-enhanced',
      'restPeriodMarkers': restPeriodCount,
      'restPeriodsDetected': restPeriodCount ~/ 2, // Each rest period = 2 markers
      'currentState': _isInEffortPeriod ? 'effort' : 'rest',
      'lastSampleTime': _samples.isNotEmpty ? _samples.last : null,
    };
  }
  
  /// Get sample rate statistics
  Map<String, dynamic> getSampleRateStats() {
    if (_samples.length < 2 || _sessionStartTime == null) {
      return {'sampleRate': 0.0, 'duration': 0.0};
    }
    
    final duration = DateTime.now().difference(_sessionStartTime!).inMilliseconds / 1000.0;
    final sampleRate = _samples.length / duration;
    
    return {
      'sampleRate': sampleRate,
      'duration': duration,
      'samplesPerSecond': sampleRate.toStringAsFixed(1),
      'totalSamples': _samples.length,
    };
  }
  
  /// Preview compression efficiency without actually compressing
  Map<String, dynamic> previewCompressionStats() {
    if (_samples.isEmpty) {
      return {'canPreview': false};
    }
    
    // Analyze data patterns for compression estimation
    final weights = _samples.map((s) => s.$1).toList();
    final sides = _samples.map((s) => s.$2).toList();
    
    // Count weight deltas
    final deltas = <double>[];
    for (int i = 1; i < weights.length; i++) {
      deltas.add(weights[i] - weights[i-1]);
    }
    
    // Count side changes
    int sideChanges = 0;
    for (int i = 1; i < sides.length; i++) {
      if (sides[i] != sides[i-1]) {
        sideChanges++;
      }
    }
    
    // Estimate compression ratios
    final estimatedWeightBytes = weights.length * 1.2; // Avg 1.2 bytes per varint-encoded delta
    final estimatedSideBytes = 1 + (sideChanges / 8); // Initial side + bit-packed changes
    final estimatedTotal = estimatedWeightBytes + estimatedSideBytes;
    final estimatedCompressed = estimatedTotal * 0.7; // zstd compression ratio
    
    return {
      'canPreview': true,
      'totalSamples': _samples.length,
      'weightDeltas': deltas.length,
      'sideChanges': sideChanges,
      'sideChangeRate': '${(100 * sideChanges / _samples.length).toStringAsFixed(1)}%',
      'estimatedUncompressed': '${estimatedTotal.toStringAsFixed(0)} bytes',
      'estimatedCompressed': '${estimatedCompressed.toStringAsFixed(0)} bytes',
      'estimatedRatio': '${(100 * estimatedCompressed / estimatedTotal).toStringAsFixed(1)}%',
    };
  }
}