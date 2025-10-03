import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../domain/services/rle_delta_compression_service.dart';

/// High-frequency data collection service with RLE-Delta compression
/// Used by max_pull and sustainable_force training modes
/// Captures 60Hz force data with aggressive compression (5-14x ratio)
class HighFrequencyDataCollectionService {
  // Configuration constants
  static const double _defaultForceThreshold = 5.0; // kg
  
  // Data storage
  final List<(double, HandSelection)> _forceData = [];

  // Session tracking
  DateTime? _sessionStartTime;
  String _trainingMode = '';
  bool _isInitialized = false;

  // Max pull mode state tracking
  bool _isCurrentlyPulling = false;

  // Background pause/resume state
  bool _isPaused = false;
  int? _pausedAtIndex;
  
  /// Initialize the service for a new training session
  void initialize({
    required String trainingMode,
    double forceThreshold = _defaultForceThreshold,
  }) {
    debugPrint('🎯 [HFDataService] initialize() called with trainingMode: $trainingMode');

    if (_isInitialized) {
      debugPrint('🧹 [HFDataService] Service was already initialized, resetting...');
      reset();
    }

    _trainingMode = trainingMode;
    _sessionStartTime = DateTime.now();
    _isInitialized = true;

    debugPrint('✅ [HFDataService] Initialized successfully - trainingMode: $_trainingMode, isInitialized: $_isInitialized');
  }
  
  /// Add a data point with automatic event detection
  /// Returns the number of events generated for this data point
  int addDataPoint(double force, HandSelection hand) {
    if (!_isInitialized) {
      debugPrint('❌ [HFDataService] addDataPoint() called but service not initialized! trainingMode: $_trainingMode');
      return 0;
    }

    // Skip data collection if paused (for max pull background handling)
    if (_isPaused) {
      return 0;
    }

    // Log first few data points to verify collection is working
    if (_forceData.length < 5) {
      debugPrint('📊 [HFDataService] addDataPoint #${_forceData.length + 1}: force=$force, hand=$hand, trainingMode=$_trainingMode');
    } else if (_forceData.length == 5) {
      debugPrint('📊 [HFDataService] Data collection working... (suppressing further logs)');
    }

    final now = DateTime.now();

    // Process data point for max_pull and sustainable_force
    if (_trainingMode == 'max_pull' || _trainingMode == 'sustainable_force') {
      return _processMaxPullDataPoint(force, hand, now);
    }

    debugPrint('❌ [HFDataService] Unknown training mode: $_trainingMode - no data collected!');
    return 0;
  }
  
  /// Process data point for max pull mode with threshold filtering
  int _processMaxPullDataPoint(double force, HandSelection hand, DateTime timestamp) {
    final isAboveThreshold = force >= _defaultForceThreshold;
    
    if (isAboveThreshold && !_isCurrentlyPulling) {
      // Transitioning from rest to pulling
      _isCurrentlyPulling = true;
      // No event tracking needed for RLE compression
    } else if (!isAboveThreshold && _isCurrentlyPulling) {
      // Transitioning from pulling to rest
      _isCurrentlyPulling = false;
    }
    
    // For RLE+Delta compression, we need to collect ALL data points (including zeros)
    // This allows the compression algorithm to efficiently store rest periods
    if (_isCurrentlyPulling) {
      // Store the force data (active pulling)
      _forceData.add((force, hand));
    } else {
      // Store zero/rest data for RLE compression
      // Use HandSelection.none for rest periods
      _forceData.add((0.0, HandSelection.none));
    }
    
    return 0; // No events generated for max_pull mode
  }

  /// Get final compressed data using RLE-Delta compression algorithm
  Future<Uint8List?> getFinalCompressedData() async {
    debugPrint('🗜️ [HFDataService] getFinalCompressedData() called - trainingMode: $_trainingMode, isInitialized: $_isInitialized, dataPoints: ${_forceData.length}');

    if (!_isInitialized || _forceData.isEmpty) {
      debugPrint('❌ [HFDataService] Cannot get compressed data - isInitialized: $_isInitialized, dataPoints: ${_forceData.length}');
      return null;
    }
    
    try {
      // For max pull mode: Use the new RLE + Delta + Side Packing algorithm
      // This provides better compression (3-7x) for typical max pull sessions
      if (_trainingMode == 'max_pull') {
        debugPrint('🗜️ [HFDataService] Using RLE+Delta compression for max_pull');
        return await RleDeltaCompressionService.compress(
          forceData: _forceData,
        );
      } else if (_trainingMode == 'sustainable_force') {
        // Sustainable force uses the same compression as max pull
        return await RleDeltaCompressionService.compress(
          forceData: _forceData,
        );
      }

      // Unknown training mode - shouldn't happen
      debugPrint('❌ [HFDataService] Unknown training mode for compression: $_trainingMode');
      return null;
    } catch (e) {
      return null;
    }
  }
  
  
  /// Reset the service for a new session
  void reset() {
    _forceData.clear();
    _sessionStartTime = null;
    _trainingMode = '';
    _isInitialized = false;
    _isCurrentlyPulling = false;
    _isPaused = false;
    _pausedAtIndex = null;
  }
  
  /// Pause data collection at current index
  void pauseAt(int currentIndex) {
    if (!_isInitialized) return;
    _isPaused = true;
    _pausedAtIndex = currentIndex;
  }

  /// Resume data collection from specified index
  void resumeFrom(int resumeIndex) {
    if (!_isInitialized || !_isPaused) return;
    _isPaused = false;
    _pausedAtIndex = null;
  }

  /// Get current pause state
  bool get isPaused => _isPaused;

  /// Get the index where data collection was paused
  int? get pausedAtIndex => _pausedAtIndex;

  /// Get current data collection index (total samples collected)
  int get currentIndex => _forceData.length;
  
  /// Get current statistics for debugging and monitoring
  Map<String, dynamic> getStatistics() {
    // Calculate session duration
    Duration? sessionDuration;
    if (_sessionStartTime != null) {
      sessionDuration = DateTime.now().difference(_sessionStartTime!);
    }

    return {
      'isInitialized': _isInitialized,
      'trainingMode': _trainingMode,
      'totalSamplesCollected': _forceData.length,
      'sessionStartTime': _sessionStartTime?.toIso8601String(),
      'sessionDuration': sessionDuration?.inSeconds,
      'estimatedUncompressedSize': _forceData.length * 8, // bytes
      'compressionAlgorithm': 'rle-delta',
      'lastSample': _forceData.isNotEmpty ? _forceData.last : null,
    };
  }
  
  /// Get current sample count
  int getCurrentSampleCount() {
    return _forceData.length;
  }
  
  /// Get sample rate statistics
  Map<String, dynamic> getSampleRateStats() {
    if (_forceData.length < 2 || _sessionStartTime == null) {
      return {'sampleRate': 0.0, 'duration': 0.0};
    }

    final duration = DateTime.now().difference(_sessionStartTime!).inMilliseconds / 1000.0;
    final sampleRate = _forceData.length / duration;

    return {
      'sampleRate': sampleRate,
      'duration': duration,
      'samplesPerSecond': sampleRate.toStringAsFixed(1),
      'totalSamples': _forceData.length,
    };
  }
  
  /// Preview compression efficiency
  Map<String, dynamic> previewCompressionStats() {
    if (_forceData.isEmpty) {
      return {'canPreview': false};
    }

    final forces = _forceData.map((s) => s.$1).toList();
    final hands = _forceData.map((s) => s.$2).toList();

    // Count force deltas
    final deltas = <double>[];
    for (int i = 1; i < forces.length; i++) {
      deltas.add(forces[i] - forces[i-1]);
    }

    // Count hand switches
    int handSwitches = 0;
    for (int i = 1; i < hands.length; i++) {
      if (hands[i] != hands[i-1]) {
        handSwitches++;
      }
    }

    // Estimate RLE-Delta compression
    final estimatedForceBytes = forces.length * 1.2; // Avg varint-encoded deltas
    final estimatedCompressed = estimatedForceBytes * 0.3; // RLE-Delta compression ratio

    return {
      'canPreview': true,
      'totalSamples': _forceData.length,
      'forceDeltas': deltas.length,
      'handSwitches': handSwitches,
      'handSwitchRate': forces.isNotEmpty ? '${(100 * handSwitches / forces.length).toStringAsFixed(1)}%' : '0%',
      'estimatedUncompressed': '${estimatedForceBytes.toStringAsFixed(0)} bytes',
      'estimatedCompressed': '${estimatedCompressed.toStringAsFixed(0)} bytes',
      'estimatedRatio': '${(100 * estimatedCompressed / estimatedForceBytes).toStringAsFixed(1)}%',
    };
  }
}