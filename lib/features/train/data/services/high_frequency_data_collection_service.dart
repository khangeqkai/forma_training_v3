import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../domain/entities/training_event_entity.dart';
import '../../domain/services/event_detection_service.dart';
import '../../domain/services/event_based_compression_service.dart';
import '../../domain/services/rle_delta_compression_service.dart';
import 'endurance_dual_stream_compression_service.dart';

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
  
  // Services
  final EventDetectionService _eventDetection = EventDetectionService();
  
  // Session tracking
  DateTime? _sessionStartTime;
  String _trainingMode = '';
  bool _isInitialized = false;
  
  // Endurance training state tracking
  String _endurancePhase = 'rest'; // 'pull', 'down', 'rest'
  
  // Max pull mode state tracking
  bool _isCurrentlyPulling = false;
  DateTime? _restStartTime;
  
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
    
    // Initialize event detection service
    _eventDetection.initialize(
      trainingMode: trainingMode,
      forceThreshold: forceThreshold,
    );
    
    debugPrint('🚀 [HFDataService] Initialized for $trainingMode mode, threshold: ${forceThreshold}kg - final state: ${_forceData.length} samples, ${_events.length} events');
  }
  
  /// Add a data point with automatic event detection
  /// Returns the number of events generated for this data point
  int addDataPoint(double force, HandSelection hand) {
    if (!_isInitialized) {
      debugPrint('❌ [HFDataService] Not initialized! Call initialize() first. Current samples: ${_forceData.length}');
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
    }
    
    // For other modes: collect all data (existing behavior)
    return _processStandardDataPoint(force, hand, now);
  }
  
  /// Process data point for max pull mode with threshold filtering
  int _processMaxPullDataPoint(double force, HandSelection hand, DateTime timestamp) {
    final detectedEvents = <TrainingEventEntity>[];
    
    final isAboveThreshold = force >= _defaultForceThreshold;
    
    if (isAboveThreshold && !_isCurrentlyPulling) {
      // Transitioning from rest to pulling
      _isCurrentlyPulling = true;
      
      // Add REST_DURATION event if we were in rest
      if (_restStartTime != null) {
        final restDuration = timestamp.difference(_restStartTime!).inSeconds;
        if (restDuration > 0) {
          detectedEvents.add(TrainingEventEntity(
            eventId: 102, // REST_DURATION
            sampleIndex: _forceData.length, // Current sample index
            payload: restDuration.clamp(1, 7200), // 1s to 2h max
            timestamp: timestamp,
          ));
          debugPrint('📍 [HFDataService] REST_DURATION: ${restDuration}s');
        }
        _restStartTime = null;
      }
      
      debugPrint('🏁 [HFDataService] Started pulling (${force.toStringAsFixed(1)}kg)');
    } else if (!isAboveThreshold && _isCurrentlyPulling) {
      // Transitioning from pulling to rest
      _isCurrentlyPulling = false;
      _restStartTime = timestamp;
      debugPrint('⏸️ [HFDataService] Started rest (${force.toStringAsFixed(1)}kg)');
    }
    
    // For RLE+Delta compression, we need to collect ALL data points (including zeros)
    // This allows the compression algorithm to efficiently store rest periods
    if (_isCurrentlyPulling) {
      // Process through event detection for pulling state events
      final stateEvents = _eventDetection.processForceData(
        force: force,
        hand: hand,
        trainingMode: _trainingMode,
        timestamp: timestamp,
      );
      detectedEvents.addAll(stateEvents);
      
      // Store the force data (active pulling)
      _forceData.add((force, hand));
      
      // Log data collection
      if (detectedEvents.isNotEmpty) {
        final eventNames = detectedEvents
            .map((e) => TrainingEventRegistry.getEventType(e.eventId)?.name ?? 'Unknown')
            .join(', ');
        debugPrint('📍 [HFDataService] Sample ${_forceData.length}: $eventNames');
      }
    } else {
      // Store zero/rest data for RLE compression
      // Use HandSelection.none for rest periods
      _forceData.add((0.0, HandSelection.none));
    }
    
    // Add all detected events
    _events.addAll(detectedEvents);
    
    return detectedEvents.length;
  }
  
  /// Process data point for standard modes (collect all data)
  int _processStandardDataPoint(double force, HandSelection hand, DateTime timestamp) {
    // Enable temporal data collection for endurance mode with dual-stream compression
    if (_trainingMode == 'endurance') {
      return _processEnduranceDataPoint(force, hand, timestamp);
    }
    
    // Process through event detection
    final detectedEvents = _eventDetection.processForceData(
      force: force,
      hand: hand,
      trainingMode: _trainingMode,
      timestamp: timestamp,
    );
    
    // Add force data point
    _forceData.add((force, hand));
    
    // Add all detected events
    _events.addAll(detectedEvents);
    
    // Log significant events
    if (detectedEvents.isNotEmpty) {
      final eventNames = detectedEvents
          .map((e) => TrainingEventRegistry.getEventType(e.eventId)?.name ?? 'Unknown')
          .join(', ');
      debugPrint('📍 [HFDataService] Sample ${_forceData.length}: $eventNames');
    }
    
    return detectedEvents.length;
  }
  
  /// Process data point for endurance mode with dual-stream temporal collection
  int _processEnduranceDataPoint(double force, HandSelection hand, DateTime timestamp) {
    final detectedEvents = <TrainingEventEntity>[];
    
    // Determine effective force based on endurance training phase
    double effectiveForce;
    
    switch (_endurancePhase) {
      case 'pull':
      case 'down':
        // PULL phase: User actively pulling, record actual kg values
        // DOWN phase: Part of pull phase until user releases below 5kg
        // Both phases record actual force readings
        effectiveForce = force;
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
    
    // NOTE: Endurance events (rep_start, rep_success, etc.) will be added externally
    // by the training controller when specific endurance state transitions occur.
    // This method only handles the main 60Hz data stream.
    
    // Add any detected non-endurance events (system events, etc.)
    final systemEvents = _eventDetection.processForceData(
      force: force,
      hand: hand,
      trainingMode: _trainingMode,
      timestamp: timestamp,
    );
    detectedEvents.addAll(systemEvents);
    
    // Add all detected events
    _events.addAll(detectedEvents);
    
    // Log data collection progress (less verbose than max pull mode)
    if (_forceData.length % 300 == 0) { // Log every 5 seconds at 60Hz
      debugPrint('📊 [HFDataService] Endurance temporal: ${_forceData.length} samples collected');
    }
    
    return detectedEvents.length;
  }
  
  /// Handle manual hand selection changes (max pull mode only)
  void processHandChange(HandSelection newHand) {
    if (!_isInitialized || _trainingMode != 'max_pull') return;
    
    final handChangeEvents = _eventDetection.processHandChange(
      newHand: newHand,
      timestamp: DateTime.now(),
    );
    
    _events.addAll(handChangeEvents);
    
    if (handChangeEvents.isNotEmpty) {
      debugPrint('👋 [HFDataService] Hand change processed: ${handChangeEvents.length} events');
    }
  }
  
  /// Handle manual rest start/end (max pull mode only)
  void processManualRest({required bool isStartingRest}) {
    if (!_isInitialized || _trainingMode != 'max_pull') return;
    
    final restEvents = _eventDetection.processManualRest(
      isStartingRest: isStartingRest,
      timestamp: DateTime.now(),
    );
    
    _events.addAll(restEvents);
    
    if (restEvents.isNotEmpty) {
      final action = isStartingRest ? 'started' : 'ended';
      debugPrint('😴 [HFDataService] Manual rest $action: ${restEvents.length} events');
    }
  }
  
  /// Handle app lifecycle changes (max pull mode only)
  void processAppLifecycleChange(String lifecycleState) {
    if (!_isInitialized || _trainingMode != 'max_pull') return;
    
    final lifecycleEvents = _eventDetection.processAppLifecycleChange(
      lifecycleState: lifecycleState,
      timestamp: DateTime.now(),
    );
    
    _events.addAll(lifecycleEvents);
    
    if (lifecycleEvents.isNotEmpty) {
      debugPrint('📱 [HFDataService] Lifecycle change ($lifecycleState): ${lifecycleEvents.length} events');
    }
  }
  
  /// Handle BLE connection changes
  void processBleConnectionChange(bool isConnected) {
    if (!_isInitialized) return;
    
    final bleEvents = _eventDetection.processBleConnectionChange(
      isConnected: isConnected,
      timestamp: DateTime.now(),
    );
    
    _events.addAll(bleEvents);
    
    if (bleEvents.isNotEmpty) {
      final status = isConnected ? 'connected' : 'disconnected';
      debugPrint('📡 [HFDataService] BLE $status: ${bleEvents.length} events');
    }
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
        // For endurance mode: Use endurance-specific dual-stream compression
        debugPrint('🚀 [HFDataService] Using endurance dual-stream compression for $_trainingMode mode');
        
        final compressed = await EnduranceDualStreamCompressionService.compress(
          forceData: _forceData,
          events: _events,
        );
        
        if (compressed != null) {
          final originalSize = _forceData.length * 8; // 8 bytes per sample (double + enum)
          final compressionRatio = originalSize / compressed.length;
          debugPrint('🗜️ [HFDataService] Endurance dual-stream compression: ${_forceData.length} samples + ${_events.length} events → ${compressed.length} bytes '
              '(${compressionRatio.toStringAsFixed(1)}x compression)');
        }
        
        return compressed;
      } else {
        // For other modes: Use event-based dual-stream compression
        debugPrint('📦 [HFDataService] Using event-based compression for $_trainingMode mode');
        
        final compressed = await EventBasedCompressionService.compress(
          forceData: _forceData,
          events: _events,
        );
        
        if (compressed != null) {
          final originalSizeEstimate = (_forceData.length * 8) + (_events.length * 12); // Rough estimate
          debugPrint('🗜️ [HFDataService] Event-based compression: ${_forceData.length} samples + ${_events.length} events → ${compressed.length} bytes '
              '(~${(100 * compressed.length / originalSizeEstimate).toStringAsFixed(1)}% ratio)');
        }
        
        return compressed;
      }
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
    _restStartTime = null;
    
    // Reset endurance training state tracking
    _endurancePhase = 'rest';
    
    _eventDetection.reset();
    debugPrint('🔄 [HFDataService] Service reset for new session - cleared $beforeSamples samples, $beforeEvents events');
  }
  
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
      'stateInfo': _eventDetection.currentStateInfo.toMap(),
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
  
  /// Get current state information from event detection
  TrainingStateInfo get currentStateInfo => _eventDetection.currentStateInfo;
  
  /// Update configuration during session
  void updateConfiguration({
    double? forceThreshold,
    Duration? restDetectionDuration,
  }) {
    if (_isInitialized) {
      _eventDetection.updateConfiguration(
        forceThreshold: forceThreshold,
        restDetectionDuration: restDetectionDuration,
      );
    }
  }
}