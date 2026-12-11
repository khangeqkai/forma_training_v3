import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../domain/services/rle_delta_compression_service.dart';

/// High-frequency data collection service with RLE-Delta compression
/// Used by max_pull training mode
/// Captures 60Hz force data with aggressive compression (5-14x ratio)
class HighFrequencyDataCollectionService {
  // Configuration constants
  static const double _defaultForceThreshold = 5.0; // kg

  /// Force (kg) from which a sample counts as pulling in a rep. A rep's
  /// duration and average force use only these samples, so the idle
  /// stretches around the pull (a released grace period) are not counted.
  static const double repPullThresholdKg = 2.0;
  
  // Data storage
  final List<(double, HandSelection)> _forceData = [];

  // Per-rep data storage (for structured training)
  final List<(double, HandSelection)> _repData = [];

  /// When each of [_repData]'s readings arrived, so rep times are measured
  /// instead of assumed from a sample rate.
  final List<Duration> _repArrivals = [];
  bool _isCollectingForRep = false;

  /// A gap between two readings longer than this is a stall (the link
  /// reports "no data" after it), not the sensor's rate: it is left out of
  /// rep times, as holds stop counting during it.
  static const Duration _stallGap = Duration(milliseconds: 500);

  /// Time on a monotonic clock, so a change of the phone's clock mid-rep
  /// can't stretch or shrink a rep.
  final Duration Function() _elapsed;

  HighFrequencyDataCollectionService({Duration Function()? elapsed})
      : _elapsed = elapsed ?? _monotonicNow;

  static final Stopwatch _monotonic = Stopwatch()..start();
  static Duration _monotonicNow() => _monotonic.elapsed;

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

    final now = _elapsed();

    // Process data point for max_pull
    if (_trainingMode == 'max_pull') {
      // Log first few data points to verify collection is working
      if (_forceData.length < 5) {
        debugPrint('📊 [HFDataService] addDataPoint #${_forceData.length + 1}: force=$force, hand=$hand, trainingMode=$_trainingMode');
      } else if (_forceData.length == 5) {
        debugPrint('📊 [HFDataService] Data collection working... (suppressing further logs)');
      }
      return _processMaxPullDataPoint(force, hand, now);
    }

    // Process data point for structured_training (per-rep collection)
    if (_trainingMode == 'structured_training') {
      // Only log when actively collecting to prevent spam
      if (_isCollectingForRep && _repData.length < 5) {
        debugPrint('📊 [HFDataService] addDataPoint #${_repData.length + 1}: force=$force, hand=$hand');
      } else if (_isCollectingForRep && _repData.length == 5) {
        debugPrint('📊 [HFDataService] Rep data collection working... (suppressing further logs)');
      }
      return _processStructuredTrainingDataPoint(force, hand, now);
    }

    debugPrint('❌ [HFDataService] Unknown training mode: $_trainingMode - no data collected!');
    return 0;
  }
  
  /// Process data point for max pull mode with threshold filtering
  int _processMaxPullDataPoint(double force, HandSelection hand, Duration arrivedAt) {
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

  /// Process data point for structured training mode (per-rep collection)
  int _processStructuredTrainingDataPoint(double force, HandSelection hand, Duration arrivedAt) {
    // Only collect if actively collecting for a rep
    if (!_isCollectingForRep) {
      // Don't log when not collecting - prevents log spam
      return 0;
    }

    // Collect all data points for the current rep
    _repData.add((force, hand));
    _repArrivals.add(arrivedAt);

    return 0; // No events generated for structured_training mode
  }

  /// Start collecting data for a new rep (structured training)
  void startCollectingForRep() {
    if (!_isInitialized) {
      debugPrint('❌ [HFDataService] startCollectingForRep() called but service not initialized!');
      return;
    }

    debugPrint('🎬 [HFDataService] Starting per-rep data collection');
    _repData.clear();
    _repArrivals.clear();
    _isCollectingForRep = true;
  }

  /// Stop collecting data for current rep and return compressed blob
  /// Returns null if no data collected
  Future<Uint8List?> stopCollectingForRep() async {
    if (!_isInitialized || !_isCollectingForRep) {
      debugPrint('❌ [HFDataService] stopCollectingForRep() called but not collecting! isInitialized: $_isInitialized, isCollecting: $_isCollectingForRep');
      return null;
    }

    if (_repData.isEmpty) {
      debugPrint('⚠️ [HFDataService] stopCollectingForRep() - no data collected for this rep');
      _isCollectingForRep = false;
      return null;
    }

    // The saved samples start and end with the pull, so the rep chart (whose
    // axis is the saved duration) shows the same span.
    final pullSamples = trimIdleEdges(_repData);
    if (pullSamples.isEmpty) {
      debugPrint('⚠️ [HFDataService] stopCollectingForRep() - rep never reached the pull threshold');
      _isCollectingForRep = false;
      return null;
    }

    debugPrint('🗜️ [HFDataService] Stopping per-rep collection - dataPoints: ${pullSamples.length} of ${_repData.length}');

    try {
      // Compress the rep data using RLE+Delta compression
      final compressedBlob = await RleDeltaCompressionService.compress(
        forceData: pullSamples,
      );

      _isCollectingForRep = false;

      // Null only for no samples, which was handled above
      if (compressedBlob == null) {
        throw StateError('The rep\'s force samples could not be compressed');
      }
      return compressedBlob;
    } catch (e) {
      // A rep with data that can't be compressed is an error, not "no data".
      debugPrint('❌ [HFDataService] Error compressing rep data: $e');
      _isCollectingForRep = false;
      rethrow;
    }
  }

  /// Reset for next rep (clear rep buffer)
  void resetForNextRep() {
    debugPrint('🔄 [HFDataService] Resetting for next rep');
    _repData.clear();
    _repArrivals.clear();
    _isCollectingForRep = false;
    _isPaused = false; // Clear pause flag for fresh rep attempt
  }

  /// Calculate max force from rep data
  double getRepMaxForce() {
    if (_repData.isEmpty) return 0.0;
    return _repData.map((e) => e.$1).reduce((a, b) => a > b ? a : b);
  }

  /// Calculate average force from rep data
  double getRepAvgForce() => averagePullForce(_repData);

  /// Mean force over the samples at or above [repPullThresholdKg]; 0 when
  /// the rep has none.
  static double averagePullForce(List<(double, HandSelection)> samples) {
    var sum = 0.0;
    var count = 0;
    for (final sample in samples) {
      if (sample.$1 >= repPullThresholdKg) {
        sum += sample.$1;
        count++;
      }
    }
    return count == 0 ? 0.0 : sum / count;
  }

  /// [samples] without the samples below [repPullThresholdKg] before the
  /// first and after the last pulling sample.
  static List<(double, HandSelection)> trimIdleEdges(
      List<(double, HandSelection)> samples) {
    final first = samples.indexWhere((e) => e.$1 >= repPullThresholdKg);
    if (first < 0) return const [];
    final last = samples.lastIndexWhere((e) => e.$1 >= repPullThresholdKg);
    return samples.sublist(first, last + 1);
  }

  /// Seconds the rep spent at or above [targetForce], to 0.1 s.
  double getTimeAboveTarget(double targetForce) =>
      _repSecondsWhere((kg) => kg >= targetForce);

  /// Seconds the rep spent pulling (at or above [repPullThresholdKg]), to
  /// 0.1 s: the rep's duration, without the idle time around the pull.
  double getRepPullSeconds() =>
      _repSecondsWhere((kg) => kg >= repPullThresholdKg);

  /// Time covered by the rep's samples that pass [counts]: their number
  /// times the measured time between readings.
  ///
  /// Measured, not taken from a nominal rate: a sensor that sends a little
  /// faster or slower than 60 Hz would otherwise save holds too long or too
  /// short. Stalls ([_stallGap]) are left out, so a gap in the readings
  /// doesn't make every sample count for more.
  double _repSecondsWhere(bool Function(double kg) counts) {
    var steadyMicros = 0;
    var steadyGaps = 0;
    for (var i = 1; i < _repArrivals.length; i++) {
      final gap = _repArrivals[i] - _repArrivals[i - 1];
      if (gap <= _stallGap) {
        steadyMicros += gap.inMicroseconds;
        steadyGaps++;
      }
    }
    if (steadyGaps == 0) return 0.0;
    final secondsPerSample =
        steadyMicros / steadyGaps / Duration.microsecondsPerSecond;
    final matching = _repData.where((e) => counts(e.$1)).length;
    return double.parse((matching * secondsPerSample).toStringAsFixed(1));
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
      }

      // Unknown training mode - shouldn't happen
      debugPrint('❌ [HFDataService] Unknown training mode for compression: $_trainingMode');
      return null;
    } catch (e) {
      // The session keeps no curve; saving it is then refused with a
      // message (SaveMaxPullSessionUseCase), so this is never silent
      debugPrint('❌ [HFDataService] Max pull samples could not be compressed: $e');
      return null;
    }
  }
  
  
  /// Reset the service for a new session
  void reset() {
    _forceData.clear();
    _repData.clear();
    _repArrivals.clear();
    _isCollectingForRep = false;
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