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
    isInPullPhase = true;
  }
  
  void endPullPhase() {
    isInPullPhase = false;
  }
  
  void reset() {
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
  final List<DateTime> _debugCallTimes = []; // ULTRA DEBUG: Track addDataPoint call frequency
  
  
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
    final beforeSamples = _forceData.length;
    final beforeEvents = _events.length;
    debugPrint('🚀 [HFDataService] INITIALIZE CALLED - Before cleanup: $beforeSamples samples, $beforeEvents events, initialized: $_isInitialized');
    debugPrint('🎯 [HFDataService] Initialize called - current state: $beforeSamples samples, $beforeEvents events, initialized: $_isInitialized');
    
    if (_isInitialized) {
      debugPrint('⚠️ [HFDataService] Already initialized, resetting...');
      reset();
    }
    
    _trainingMode = trainingMode;
    _sessionStartTime = DateTime.now();
    _isInitialized = true;
    
    // No event detection needed - max_pull uses RLE compression (force data only)
    // Endurance mode manages its own events externally
    
    debugPrint('🚀 [HFDataService] Initialized for $trainingMode mode, threshold: ${forceThreshold}kg - final state: ${_forceData.length} samples, ${_events.length} events');
  }
  
  /// Add a data point with automatic event detection
  /// Returns the number of events generated for this data point
  int addDataPoint(double force, HandSelection hand) {
    if (!_isInitialized) {
      debugPrint('❌ [HFDataService] Not initialized! Call initialize() first. Current samples: ${_forceData.length}');
      return 0;
    }
    
    // Skip data collection if paused (for max pull background handling)
    if (_isPaused) {
      debugPrint('⏸️ [HFDataService] Data collection paused - ignoring data point');
      return 0;
    }
    
    // ULTRA DEBUG: Track call frequency to detect 2x sample rate issue
    final now = DateTime.now();
    _debugCallTimes.add(now);
    
    // Track call stack to identify multiple data sources
    final stackTrace = StackTrace.current.toString();
    final isFromTrainingStateManager = stackTrace.contains('TrainingStateManager');
    
    // Keep only last 60 calls for rate calculation (1 second at 60Hz)
    while (_debugCallTimes.length > 60) {
      _debugCallTimes.removeAt(0);
    }
    
    // Log sample rate every 60 samples to detect frequency changes
    if (_forceData.isNotEmpty && _forceData.length % 60 == 0 && _debugCallTimes.length >= 10) {
      final duration = now.difference(_debugCallTimes.first).inMilliseconds;
      final rate = ((_debugCallTimes.length - 1) * 1000.0 / duration);
      debugPrint('📊 [HFDataService] SAMPLE RATE: ${rate.toStringAsFixed(1)}Hz (total: ${_forceData.length} samples) - From TSM: $isFromTrainingStateManager');
    }
    
    // For max pull mode: Only collect data above threshold
    if (_trainingMode == 'max_pull') {
      return _processMaxPullDataPoint(force, hand, now);
    } else if (_trainingMode == 'endurance') {
      return _processEnduranceDataPoint(force, hand, now);
    }
    
    // Unknown mode - shouldn't happen
    debugPrint('⚠️ [HFDataService] Unknown training mode: $_trainingMode');
    return 0;
  }
  
  /// Process data point for max pull mode with threshold filtering
  int _processMaxPullDataPoint(double force, HandSelection hand, DateTime timestamp) {
    final isAboveThreshold = force >= _defaultForceThreshold;
    
    if (isAboveThreshold && !_isCurrentlyPulling) {
      // Transitioning from rest to pulling
      _isCurrentlyPulling = true;
      // No event tracking needed for RLE compression
      debugPrint('🏁 [HFDataService] Started pulling (${force.toStringAsFixed(1)}kg)');
    } else if (!isAboveThreshold && _isCurrentlyPulling) {
      // Transitioning from pulling to rest
      _isCurrentlyPulling = false;
      debugPrint('⏸️ [HFDataService] Started rest (${force.toStringAsFixed(1)}kg)');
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
    // No need for EventDetectionService in endurance mode as all events are managed externally.
    
    // Log data collection progress (less verbose than max pull mode)
    if (_forceData.length % 300 == 0) { // Log every 5 seconds at 60Hz
      debugPrint('📊 [HFDataService] Endurance temporal: ${_forceData.length} samples collected');
    }
    
    return 0; // No events generated internally for endurance mode
  }
  
  
  
  
  
  /// Add endurance-specific event with precise sample index (Option A: Immediate Event Recording)
  void addEnduranceEvent({
    required int eventId,
    DateTime? timestamp,
  }) {
    if (!_isInitialized || _trainingMode != 'endurance') {
      debugPrint('⚠️ [HFDataService] Cannot add endurance event: not initialized or wrong mode. Initialized: $_isInitialized, mode: $_trainingMode, samples: ${_forceData.length}');
      return;
    }
    
    // Calculate precise sample index using interpolation for Option A
    final currentSampleIndex = _forceData.length;
    final eventTimestamp = timestamp ?? DateTime.now();
    
    debugPrint('🎯 [HFDataService] addEnduranceEvent() - eventId: $eventId, sampleIndex: $currentSampleIndex, timestamp: $eventTimestamp, total samples now: ${_forceData.length}');
    
    // Create the endurance event
    final event = TrainingEventEntity(
      eventId: eventId,
      sampleIndex: currentSampleIndex,
      timestamp: eventTimestamp,
    );
    
    _events.add(event);
    
    final eventName = TrainingEventRegistry.getEventType(eventId)?.name ?? 'Unknown';
    debugPrint('🎯 [HFDataService] Endurance event: $eventName at sample $currentSampleIndex');
  }
  
  /// Helper methods for specific endurance events
  void addEnduranceRepStart({DateTime? timestamp}) {
    addEnduranceEvent(eventId: 12, timestamp: timestamp); // ENDURANCE_REP_START
  }
  
  void addEnduranceRepSuccess({DateTime? timestamp}) {
    debugPrint('🎯 [HFDataService] addEnduranceRepSuccess() called with ${_forceData.length} samples collected');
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
      debugPrint('📦 [HFDataService] No force data available for rep extraction');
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
      debugPrint('⚠️ [HFDataService] No matching ENDURANCE_REP_START event found for timestamp $repStartTime');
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
      debugPrint('⚠️ [HFDataService] Invalid start sample index: $startSampleIndex (total samples: ${_forceData.length})');
      return [];
    }
    
    final actualEndIndex = endSampleIndex.clamp(startSampleIndex, _forceData.length);
    final repForceData = _forceData.sublist(startSampleIndex, actualEndIndex);
    
    debugPrint('📊 [HFDataService] Extracted ${repForceData.length} force samples for rep (samples $startSampleIndex → $actualEndIndex)');
    return repForceData;
  }
  
  /// Extract events for a specific rep time range
  List<TrainingEventEntity> getRepEvents(DateTime repStartTime, DateTime repEndTime) {
    if (!_isInitialized || _events.isEmpty) {
      debugPrint('📦 [HFDataService] No events available for rep extraction');
      return [];
    }
    
    // Find events within the rep time range
    final repEvents = _events.where((event) => 
      event.timestamp.isAfter(repStartTime) && 
      event.timestamp.isBefore(repEndTime)
    ).toList();
    
    debugPrint('📊 [HFDataService] Extracted ${repEvents.length} events for rep (${repStartTime.millisecondsSinceEpoch} → ${repEndTime.millisecondsSinceEpoch})');
    return repEvents;
  }

  /// Find the most recent ENDURANCE_REP_START event timestamp
  DateTime? getMostRecentRepStartTime() {
    if (!_isInitialized || _events.isEmpty) {
      debugPrint('📦 [HFDataService] No events available for rep start lookup');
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
      debugPrint('📊 [HFDataService] Found most recent rep start at ${mostRecentRepStart.timestamp} (sample ${mostRecentRepStart.sampleIndex})');
      return mostRecentRepStart.timestamp;
    } else {
      debugPrint('📦 [HFDataService] No ENDURANCE_REP_START events found');
      return null;
    }
  }
  
  /// Update endurance training phase for proper force data handling
  void updateEndurancePhase(String phase) {
    if (!_isInitialized || _trainingMode != 'endurance') return;
    
    final previousPhase = _endurancePhase;
    _endurancePhase = phase.toLowerCase();
    debugPrint('🎯 [HFDataService] Endurance phase: $previousPhase → $phase (sample ${_forceData.length})');
  }
  
  /// Get final compressed data using RLE + Delta compression algorithm for max pull
  /// Falls back to event-based compression for other training modes
  Future<Uint8List?> getFinalCompressedData() async {
    if (!_isInitialized || _forceData.isEmpty) {
      debugPrint('📦 [HFDataService] No data to compress');
      return null;
    }
    
    try {
      // For max pull mode: Use the new RLE + Delta + Side Packing algorithm
      // This provides better compression (3-7x) for typical max pull sessions
      if (_trainingMode == 'max_pull') {
        debugPrint('🚀 [HFDataService] Using RLE+Delta compression for max pull mode');
        
        // First analyze compression potential
        final stats = RleDeltaCompressionService.analyzeCompressionPotential(
          forceData: _forceData,
        );
        debugPrint('📊 [HFDataService] Compression analysis: ${stats['zeroPercentage']} zeros, '
            '${stats['activeSamples']} active samples, ${stats['compressionFactor']} expected');
        
        // Compress using RLE + Delta algorithm
        final compressed = await RleDeltaCompressionService.compress(
          forceData: _forceData,
        );
        
        if (compressed != null) {
          final originalSize = _forceData.length * 3; // ~3 bytes per sample
          debugPrint('🗜️ [HFDataService] RLE+Delta compression: ${_forceData.length} samples → ${compressed.length} bytes '
              '(${(100 * compressed.length / originalSize).toStringAsFixed(1)}% ratio, '
              '${(originalSize / compressed.length).toStringAsFixed(1)}x compression)');
        }
        
        return compressed;
      } else if (_trainingMode == 'endurance') {
        // For endurance mode: Use OPTIMIZED hand-switch-only compression
        debugPrint('🚀 [HFDataService] Using OPTIMIZED endurance compression (hand-switch-only) for $_trainingMode mode');
        
        // Show compression analysis before compression
        final analysis = OptimizedEnduranceCompressionService.analyzeCompressionGains(
          forceData: _forceData,
          events: _events,
        );
        if (analysis['canAnalyze'] == true) {
          debugPrint('📊 [HFDataService] Hand switches: ${analysis['handSwitches']} (${analysis['handSwitchRate']} of samples)');
          debugPrint('📊 [HFDataService] Hand storage: ${analysis['currentHandStorage']} → ${analysis['newHandStorage']} (${analysis['handStorageSavings']})');
        }
        
        final compressed = await OptimizedEnduranceCompressionService.compress(
          forceData: _forceData,
          events: _events,
        );
        
        if (compressed != null) {
          final originalSize = _forceData.length * 8; // 8 bytes per sample (double + enum)
          final compressionRatio = originalSize / compressed.length;
          debugPrint('🗜️ [HFDataService] OPTIMIZED endurance compression: ${_forceData.length} samples + ${_events.length} events → ${compressed.length} bytes '
              '(${compressionRatio.toStringAsFixed(1)}x compression)');
        }
        
        return compressed;
      }
      
      // Unknown training mode - shouldn't happen
      debugPrint('⚠️ [HFDataService] Unknown training mode for compression: $_trainingMode');
      return null;
    } catch (e) {
      debugPrint('❌ [HFDataService] Compression failed: $e');
      return null;
    }
  }
  
  
  /// Reset the service for a new session
  void reset() {
    final beforeSamples = _forceData.length;
    final beforeEvents = _events.length;
    
    _forceData.clear();
    _events.clear();
    _debugCallTimes.clear(); // ULTRA DEBUG: Clear call frequency tracking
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
    
    debugPrint('🔄 [HFDataService] Service reset for new session - cleared $beforeSamples samples, $beforeEvents events');
  }
  
  /// Pause data collection at current index (for max pull background handling)
  void pauseAt(int currentIndex) {
    if (!_isInitialized || _trainingMode != 'max_pull') {
      debugPrint('⚠️ [HFDataService] pauseAt() only supported for initialized max_pull mode');
      return;
    }
    
    _isPaused = true;
    _pausedAtIndex = currentIndex;
    debugPrint('⏸️ [HFDataService] Data collection paused at index $currentIndex (${_forceData.length} samples collected)');
  }
  
  /// Resume data collection from specified index (for max pull background handling)
  void resumeFrom(int resumeIndex) {
    if (!_isInitialized || _trainingMode != 'max_pull') {
      debugPrint('⚠️ [HFDataService] resumeFrom() only supported for initialized max_pull mode');
      return;
    }
    
    if (!_isPaused) {
      debugPrint('⚠️ [HFDataService] resumeFrom() called but service was not paused');
      return;
    }
    
    _isPaused = false;
    debugPrint('▶️ [HFDataService] Data collection resumed from index $resumeIndex (previously paused at ${_pausedAtIndex ?? 'unknown'})');
    debugPrint('📊 [HFDataService] Continuation: ${_forceData.length} samples preserved, ready for new data');
    _pausedAtIndex = null;
  }
  
  /// Pause data collection with endurance phase preservation (for endurance background handling)
  void pauseAtWithPhase(int currentIndex, String endurancePhase) {
    if (!_isInitialized) {
      debugPrint('⚠️ [HFDataService] pauseAtWithPhase() only supported for initialized training sessions');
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
      debugPrint('⏸️ [HFDataService] Endurance data collection paused at index $currentIndex, phase: $endurancePhase (${_forceData.length} samples collected)');
    } else {
      debugPrint('⚠️ [HFDataService] pauseAtWithPhase() not supported for training mode: $_trainingMode');
    }
  }
  
  /// Resume data collection with endurance phase restoration (for endurance background handling)
  void resumeFromWithPhase(int resumeIndex, String endurancePhase) {
    if (!_isInitialized) {
      debugPrint('⚠️ [HFDataService] resumeFromWithPhase() only supported for initialized training sessions');
      return;
    }
    
    if (!_isPaused) {
      debugPrint('⚠️ [HFDataService] resumeFromWithPhase() called but service was not paused');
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
      debugPrint('▶️ [HFDataService] Endurance data collection resumed from index $resumeIndex, phase: $endurancePhase (previously paused at ${_pausedAtIndex ?? 'unknown'})');
      debugPrint('📊 [HFDataService] Continuation: ${_forceData.length} samples preserved, ready for new data');
      _pausedAtIndex = null;
    } else {
      debugPrint('⚠️ [HFDataService] resumeFromWithPhase() not supported for training mode: $_trainingMode');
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
    debugPrint('🎯 [HFDataService] Started pull phase for current rep');
  }
  
  /// End pull phase for current rep
  void endRepPullPhase() {
    if (!_isInitialized || _trainingMode != 'endurance') return;
    _currentRepData.endPullPhase();
    debugPrint('🎯 [HFDataService] Ended pull phase for current rep - max force: ${_currentRepData.maxForce.toStringAsFixed(1)}kg');
  }
  
  /// Get current rep data for breakdown saving
  RepData getCurrentRepData() {
    return _currentRepData;
  }
  
  /// Reset current rep data for next rep
  void resetCurrentRepData() {
    if (!_isInitialized || _trainingMode != 'endurance') return;
    debugPrint('🔄 [HFDataService] Resetting rep data (was: ${_currentRepData.forceData.length} samples, ${_currentRepData.maxForce.toStringAsFixed(1)}kg max)');
    _currentRepData.reset();
  }
  
}