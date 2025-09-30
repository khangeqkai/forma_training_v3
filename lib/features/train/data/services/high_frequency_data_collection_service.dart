import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../domain/entities/training_event_entity.dart';
import '../../domain/services/rle_delta_compression_service.dart';
import 'endurance_dual_stream_compression_service.dart';
import 'optimized_endurance_compression_service.dart';

/// Simple rep data tracker for endurance training
class RepData {
  final List<double> forceData = [];
  double maxForce = 0.0;
  bool isInPullPhase = false;
  
  void addForceValue(double force) {
    if (isInPullPhase) {
      // Filter values <5kg to 0 for optimal compression (matches compression algorithm)
      final filteredForce = force < 5.0 ? 0.0 : force;
      forceData.add(filteredForce);
      // Track max from original force (not filtered) for meaningful data check
      maxForce = math.max(maxForce, force);
    }
  }
  
  void startPullPhase() {
    debugPrint('🟢 [RepData] startPullPhase() - isInPullPhase set to TRUE');
    isInPullPhase = true;
  }

  void endPullPhase() {
    debugPrint('🔴 [RepData] endRepPullPhase() - isInPullPhase set to FALSE (collected ${forceData.length} samples, max: ${maxForce.toStringAsFixed(1)}kg)');
    isInPullPhase = false;
  }
  
  void reset() {
    debugPrint('🧹 [RepData] reset() - clearing ${forceData.length} samples (was ${maxForce.toStringAsFixed(1)}kg max), isInPullPhase: $isInPullPhase');
    forceData.clear();
    maxForce = 0.0;
    isInPullPhase = false;
  }
  
  bool get hasMeaningfulData => maxForce >= 5.0;
}

/// Enhanced high-frequency data collection service with event-based compression
/// Implements the comprehensive event-based dual-stream compression algorithm
/// Provides 50-65% storage reduction with rich event context and analytics
class HighFrequencyDataCollectionService {
  // Configuration constants
  static const double _defaultForceThreshold = 5.0; // kg
  
  // Data storage
  final List<(double, HandSelection)> _forceData = [];
  final List<TrainingEventEntity> _events = [];
  
  
  // Session tracking
  DateTime? _sessionStartTime;
  String _trainingMode = '';
  bool _isInitialized = false;
  
  // Endurance training state tracking
  String _endurancePhase = 'rest'; // 'pull', 'down', 'rest'
  final RepData _currentRepData = RepData(); // Track current rep data
  
  // Max pull mode state tracking
  bool _isCurrentlyPulling = false;
  
  // Background pause/resume state for max pull training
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

    // For max pull mode: Only collect data above threshold
    if (_trainingMode == 'max_pull') {
      return _processMaxPullDataPoint(force, hand, now);
    } else if (_trainingMode == 'sustainable_force') {
      // Sustainable force uses the same processing as max pull
      return _processMaxPullDataPoint(force, hand, now);
    } else if (_trainingMode == 'endurance') {
      return _processEnduranceDataPoint(force, hand, now);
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
  
  
  /// Process data point for endurance mode with dual-stream temporal collection
  int _processEnduranceDataPoint(double force, HandSelection hand, DateTime timestamp) {
    // Determine effective force based on endurance training phase
    double effectiveForce;
    
    switch (_endurancePhase) {
      case 'pull':
      case 'down':
        // PULL phase: User actively pulling, record actual kg values
        // DOWN phase: Part of pull phase until user releases below 5kg
        // Both phases record actual force readings
        effectiveForce = force;
        
        // ✅ NEW: Collect rep data during pull phases for simplified breakdown
        _currentRepData.addForceValue(force);
              break;
      case 'rest':
      default:
        // REST periods (RH/LH IN X, REST X) and all other states: treat as 0kg
        // This enables RLE compression to efficiently handle rest periods
        effectiveForce = 0.0;
        break;
    }
    
    // Store the data point with precise timing for 60Hz stream
    _forceData.add((effectiveForce, hand));
    
    // NOTE: Endurance events (rep_start, rep_success, etc.) are added externally
    // by the training controller when specific endurance state transitions occur.
    // This method only handles the main 60Hz data stream.
    
    return 0; // No events generated internally for endurance mode
  }
  
  
  
  
  
  /// Add endurance-specific event with precise sample index (Option A: Immediate Event Recording)
  void addEnduranceEvent({
    required int eventId,
    DateTime? timestamp,
  }) {
    if (!_isInitialized || _trainingMode != 'endurance') {
      return;
    }
    
    final currentSampleIndex = _forceData.length;
    final eventTimestamp = timestamp ?? DateTime.now();
    
    // Create the endurance event
    final event = TrainingEventEntity(
      eventId: eventId,
      sampleIndex: currentSampleIndex,
      timestamp: eventTimestamp,
    );
    
    _events.add(event);
  }
  
  /// Helper methods for specific endurance events
  void addEnduranceRepStart({DateTime? timestamp}) {
    addEnduranceEvent(eventId: 12, timestamp: timestamp); // ENDURANCE_REP_START
  }
  
  void addEnduranceRepSuccess({DateTime? timestamp}) {
    addEnduranceEvent(eventId: 13, timestamp: timestamp); // ENDURANCE_REP_SUCCESS
  }
  
  void addEnduranceRepFailed({DateTime? timestamp}) {
    addEnduranceEvent(eventId: 14, timestamp: timestamp); // ENDURANCE_REP_FAILED
  }
  
  void addEnduranceRepSkip({DateTime? timestamp}) {
    addEnduranceEvent(eventId: 15, timestamp: timestamp); // ENDURANCE_REP_SKIP
  }
  
  void addEnduranceRepRestSkip({DateTime? timestamp}) {
    addEnduranceEvent(eventId: 16, timestamp: timestamp); // ENDURANCE_REP_REST_SKIP
  }
  
  void addEnduranceSetRestSkip({DateTime? timestamp}) {
    addEnduranceEvent(eventId: 17, timestamp: timestamp); // ENDURANCE_SET_REST_SKIP
  }
  
  /// Extract force data for a specific rep time range using event-based sample indexing
  List<(double, HandSelection)> getRepForceData(DateTime repStartTime, DateTime repEndTime) {
    if (!_isInitialized || _forceData.isEmpty) {
      return [];
    }
    
    // Find the ENDURANCE_REP_START event closest to repStartTime
    TrainingEventEntity? repStartEvent;
    for (final event in _events) {
      if (event.eventId == 12 && // ENDURANCE_REP_START
          event.timestamp.isAfter(repStartTime.subtract(const Duration(milliseconds: 100))) &&
          event.timestamp.isBefore(repStartTime.add(const Duration(milliseconds: 100)))) {
        repStartEvent = event;
        break;
      }
    }
    
    if (repStartEvent == null) {
      return [];
    }
    
    // Find the next ENDURANCE_REP_START event to determine rep end sample index
    TrainingEventEntity? nextRepStartEvent;
    for (final event in _events) {
      if (event.eventId == 12 && // ENDURANCE_REP_START
          event.sampleIndex > repStartEvent.sampleIndex) {
        nextRepStartEvent = event;
        break;
      }
    }
    
    final startSampleIndex = repStartEvent.sampleIndex;
    final endSampleIndex = nextRepStartEvent?.sampleIndex ?? _forceData.length;
    
    // Extract force data between sample indices
    if (startSampleIndex >= _forceData.length || startSampleIndex < 0) {
      return [];
    }
    
    final actualEndIndex = endSampleIndex.clamp(startSampleIndex, _forceData.length);
    final repForceData = _forceData.sublist(startSampleIndex, actualEndIndex);
    
    return repForceData;
  }
  
  /// Extract events for a specific rep time range
  List<TrainingEventEntity> getRepEvents(DateTime repStartTime, DateTime repEndTime) {
    if (!_isInitialized || _events.isEmpty) {
      return [];
    }
    
    // Find events within the rep time range
    final repEvents = _events.where((event) => 
      event.timestamp.isAfter(repStartTime) && 
      event.timestamp.isBefore(repEndTime)
    ).toList();
    
    return repEvents;
  }

  /// Find the most recent ENDURANCE_REP_START event timestamp
  DateTime? getMostRecentRepStartTime() {
    if (!_isInitialized || _events.isEmpty) {
      return null;
    }
    
    // Find the most recent ENDURANCE_REP_START event (eventId: 12)
    TrainingEventEntity? mostRecentRepStart;
    for (final event in _events.reversed) {
      if (event.eventId == 12) { // ENDURANCE_REP_START
        mostRecentRepStart = event;
        break;
      }
    }
    
    if (mostRecentRepStart != null) {
      return mostRecentRepStart.timestamp;
    } else {
      return null;
    }
  }
  
  /// Update endurance training phase for proper force data handling
  void updateEndurancePhase(String phase) {
    if (!_isInitialized || _trainingMode != 'endurance') return;
    _endurancePhase = phase.toLowerCase();
  }
  
  /// Get final compressed data using RLE + Delta compression algorithm for max pull
  /// Falls back to event-based compression for other training modes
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
      } else if (_trainingMode == 'endurance') {
        debugPrint('🗜️ [HFDataService] Using optimized endurance compression');
        return await OptimizedEnduranceCompressionService.compress(
          forceData: _forceData,
          events: _events,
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
    _events.clear();
    _sessionStartTime = null;
    _trainingMode = '';
    _isInitialized = false;
    
    // Reset max pull mode state tracking
    _isCurrentlyPulling = false;
    
    // Reset endurance training state tracking
    _endurancePhase = 'rest';
    
    // Reset pause state
    _isPaused = false;
    _pausedAtIndex = null;
  }
  
  /// Pause data collection at current index (for max pull background handling)
  void pauseAt(int currentIndex) {
    if (!_isInitialized || _trainingMode != 'max_pull') {
      return;
    }
    
    _isPaused = true;
    _pausedAtIndex = currentIndex;
  }
  
  /// Resume data collection from specified index (for max pull background handling)
  void resumeFrom(int resumeIndex) {
    if (!_isInitialized || _trainingMode != 'max_pull') {
      return;
    }
    
    if (!_isPaused) {
      return;
    }
    
    _isPaused = false;
    _pausedAtIndex = null;
  }
  
  /// Pause data collection with endurance phase preservation (for endurance background handling)
  void pauseAtWithPhase(int currentIndex, String endurancePhase) {
    if (!_isInitialized) {
      return;
    }
    
    if (_trainingMode == 'max_pull') {
      // For max pull, use existing logic
      pauseAt(currentIndex);
      return;
    } else if (_trainingMode == 'endurance') {
      // For endurance, pause and preserve phase
      _isPaused = true;
      _pausedAtIndex = currentIndex;
      // _endurancePhase is already preserved since it's not reset during pause
    }
  }
  
  /// Resume data collection with endurance phase restoration (for endurance background handling)
  void resumeFromWithPhase(int resumeIndex, String endurancePhase) {
    if (!_isInitialized) {
      return;
    }
    
    if (!_isPaused) {
      return;
    }
    
    if (_trainingMode == 'max_pull') {
      // For max pull, use existing logic
      resumeFrom(resumeIndex);
      return;
    } else if (_trainingMode == 'endurance') {
      // For endurance, resume and restore phase
      _isPaused = false;
      _endurancePhase = endurancePhase.toLowerCase();
      _pausedAtIndex = null;
    }
  }
  
  /// Get current pause state
  bool get isPaused => _isPaused;
  
  /// Get the index where data collection was paused
  int? get pausedAtIndex => _pausedAtIndex;
  
  /// Get current data collection index (total samples collected)
  int get currentIndex => _forceData.length;
  
  /// Get current endurance phase (for endurance background handling)
  String get currentEndurancePhase => _endurancePhase;
  
  /// Get current statistics for debugging and monitoring  
  Map<String, dynamic> getStatistics() {
    // Analyze event distribution
    final eventCounts = <String, int>{};
    for (final event in _events) {
      final eventName = TrainingEventRegistry.getEventType(event.eventId)?.name ?? 'Unknown';
      eventCounts[eventName] = (eventCounts[eventName] ?? 0) + 1;
    }
    
    // Calculate session duration
    Duration? sessionDuration;
    if (_sessionStartTime != null) {
      sessionDuration = DateTime.now().difference(_sessionStartTime!);
    }
    
    return {
      'isInitialized': _isInitialized,
      'trainingMode': _trainingMode,
      'totalSamplesCollected': _forceData.length,
      'totalEventsGenerated': _events.length,
      'sessionStartTime': _sessionStartTime?.toIso8601String(),
      'sessionDuration': sessionDuration?.inSeconds,
      'estimatedUncompressedSize': (_forceData.length * 8) + (_events.length * 12), // bytes
      'compressionAlgorithm': 'event-based-dual-stream',
      'eventBreakdown': eventCounts,
      'lastSample': _forceData.isNotEmpty ? _forceData.last : null,
      'recentEvents': _events.take(5).map((e) => {
        'eventId': e.eventId,
        'eventName': TrainingEventRegistry.getEventType(e.eventId)?.name ?? 'Unknown',
        'sampleIndex': e.sampleIndex,
        'payload': e.payload,
      }).toList(),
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
      'eventsPerSecond': duration > 0 ? (_events.length / duration).toStringAsFixed(2) : '0',
    };
  }
  
  /// Preview compression efficiency and analytics richness
  Map<String, dynamic> previewCompressionStats() {
    if (_forceData.isEmpty) {
      return {'canPreview': false};
    }
    
    // For endurance mode: Use endurance-specific preview
    if (_trainingMode == 'endurance') {
      return EnduranceDualStreamCompressionService.previewEnduranceCompression(
        forceData: _forceData,
        events: _events,
      );
    }
    
    // For other modes: Original analysis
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
    
    // Analyze events
    final eventsByType = <String, int>{};
    for (final event in _events) {
      final eventName = TrainingEventRegistry.getEventType(event.eventId)?.name ?? 'Unknown';
      eventsByType[eventName] = (eventsByType[eventName] ?? 0) + 1;
    }
    
    // Estimate compression
    final estimatedForceBytes = forces.length * 1.2; // Avg varint-encoded deltas
    final estimatedEventBytes = _events.length * 2.5; // Event IDs + sample indices + payloads
    final estimatedTotal = estimatedForceBytes + estimatedEventBytes;
    final estimatedCompressed = estimatedTotal * 0.6; // Event-based compression ratio
    
    return {
      'canPreview': true,
      'totalSamples': _forceData.length,
      'totalEvents': _events.length,
      'forceDeltas': deltas.length,
      'handSwitches': handSwitches,
      'handSwitchRate': forces.isNotEmpty ? '${(100 * handSwitches / forces.length).toStringAsFixed(1)}%' : '0%',
      'eventsByType': eventsByType,
      'estimatedUncompressed': '${estimatedTotal.toStringAsFixed(0)} bytes',
      'estimatedCompressed': '${estimatedCompressed.toStringAsFixed(0)} bytes',
      'estimatedRatio': '${(100 * estimatedCompressed / estimatedTotal).toStringAsFixed(1)}%',
      'analyticsRichness': {
        'hasEvents': _events.isNotEmpty,
        'hasHandSwitching': handSwitches > 0,
        'hasStateTransitions': eventsByType.isNotEmpty,
        'compressionWithContext': 'Full event timeline preserved',
      },
    };
  }
  
  // === NEW: Simplified Rep Breakdown Methods ===
  
  /// Start pull phase for current rep
  void startRepPullPhase() {
    if (!_isInitialized || _trainingMode != 'endurance') return;
    _currentRepData.startPullPhase();
  }
  
  /// End pull phase for current rep
  void endRepPullPhase() {
    if (!_isInitialized || _trainingMode != 'endurance') return;
    _currentRepData.endPullPhase();
  }
  
  /// Get current rep data for breakdown saving
  RepData getCurrentRepData() {
    return _currentRepData;
  }
  
  /// Reset current rep data for next rep
  void resetCurrentRepData() {
    if (!_isInitialized || _trainingMode != 'endurance') return;
    _currentRepData.reset();
  }
  
}