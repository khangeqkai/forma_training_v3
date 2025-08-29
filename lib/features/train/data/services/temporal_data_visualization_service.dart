import 'package:flutter/foundation.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../domain/services/event_based_compression_service.dart';

/// Service for visualizing temporal data from max pull sessions
class TemporalDataVisualizationService {
  /// Decompress and analyze temporal data
  static Future<TemporalDataAnalysis> analyzeTemporalData(
    Uint8List? temporalDataBlob,
    DateTime sessionStartTime,
  ) async {
    if (temporalDataBlob == null || temporalDataBlob.isEmpty) {
      return TemporalDataAnalysis.empty();
    }

    try {
      // Decompress the temporal data directly via compression service
      final timeline = await EventBasedCompressionService.decompress(
        compressedData: temporalDataBlob,
        sessionStartTime: sessionStartTime,
      );

      if (timeline == null || timeline.timelinePoints.isEmpty) {
        return TemporalDataAnalysis.empty();
      }

      // Separate left and right hand data from timeline points
      final leftHandData = <TemporalDataPoint>[];
      final rightHandData = <TemporalDataPoint>[];

      for (final point in timeline.timelinePoints) {
        // Determine hand selection from events at this point
        HandSelection currentHand = HandSelection.none;
        for (final event in point.events) {
          if (event.eventId == 8 && event.payload != null) { // HAND_SWITCH
            currentHand = event.payload == 0 ? HandSelection.left : 
                         event.payload == 1 ? HandSelection.right : 
                         HandSelection.none;
          }
        }
        
        final dataPoint = TemporalDataPoint(
          timestamp: point.timestamp,
          force: double.parse(point.force.toStringAsFixed(1)), // Ensure 1 decimal place precision
          hand: currentHand,
        );

        if (currentHand == HandSelection.left) {
          leftHandData.add(dataPoint);
        } else if (currentHand == HandSelection.right) {
          rightHandData.add(dataPoint);
        }
      }

      // Calculate statistics
      final totalDataPoints = timeline.timelinePoints.length;
      final sessionDuration = timeline.sessionDuration;
      
      final leftStats = _calculateHandStatistics(leftHandData);
      final rightStats = _calculateHandStatistics(rightHandData);
      
      // Calculate frequency
      final frequencyHz = sessionDuration.inMilliseconds > 0 
          ? (totalDataPoints * 1000) / sessionDuration.inMilliseconds
          : 0.0;

      debugPrint('📊 [TemporalViz] Analyzed $totalDataPoints data points over ${sessionDuration.inSeconds}s (${frequencyHz.toStringAsFixed(1)}Hz)');
      debugPrint('📊 [TemporalViz] Left: ${leftHandData.length} points, Right: ${rightHandData.length} points');

      return TemporalDataAnalysis(
        totalDataPoints: totalDataPoints,
        sessionDuration: sessionDuration,
        frequencyHz: frequencyHz,
        leftHandData: leftHandData,
        rightHandData: rightHandData,
        leftHandStats: leftStats,
        rightHandStats: rightStats,
        isValid: true,
      );
    } catch (e) {
      debugPrint('❌ [TemporalViz] Error analyzing temporal data: $e');
      return TemporalDataAnalysis.empty();
    }
  }

  /// Calculate statistics for a specific hand
  static HandStatistics _calculateHandStatistics(List<TemporalDataPoint> data) {
    if (data.isEmpty) {
      return HandStatistics.empty();
    }

    final forces = data.map((d) => d.force).toList();
    forces.sort();

    final double minForce = forces.first;
    final double maxForce = forces.last;
    final double avgForce = forces.reduce((a, b) => a + b) / forces.length;
    
    // Calculate median
    final double medianForce = forces.length % 2 == 0
        ? (forces[forces.length ~/ 2 - 1] + forces[forces.length ~/ 2]) / 2
        : forces[forces.length ~/ 2];

    // Calculate 90th percentile
    final int p90Index = ((forces.length - 1) * 0.9).round();
    final double p90Force = forces[p90Index];

    // Calculate duration with force > 10kg
    final significantForcePoints = data.where((d) => d.force > 10.0).length;
    final significantForceDuration = Duration(
      milliseconds: (significantForcePoints * 16.67).round(), // 60Hz = 16.67ms per point
    );

    return HandStatistics(
      totalPoints: data.length,
      minForce: minForce,
      maxForce: maxForce,
      avgForce: avgForce,
      medianForce: medianForce,
      p90Force: p90Force,
      significantForceDuration: significantForceDuration,
    );
  }

  /// Export temporal data to CSV format
  static Future<String> exportToCsv(
    Uint8List? temporalDataBlob,
    DateTime sessionStartTime,
  ) async {
    final analysis = await analyzeTemporalData(temporalDataBlob, sessionStartTime);
    
    if (!analysis.isValid) {
      return 'timestamp,hand,force_kg\n# No temporal data available';
    }

    final buffer = StringBuffer();
    buffer.writeln('timestamp,hand,force_kg');

    // Combine and sort all data points by timestamp
    final allPoints = <TemporalDataPoint>[];
    allPoints.addAll(analysis.leftHandData);
    allPoints.addAll(analysis.rightHandData);
    allPoints.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    for (final point in allPoints) {
      final timestampMs = point.timestamp.millisecondsSinceEpoch;
      final handName = point.hand == HandSelection.left ? 'left' : 'right';
      buffer.writeln('$timestampMs,$handName,${point.force.toStringAsFixed(1)}');
    }

    return buffer.toString();
  }
}

/// Represents a single temporal data point
class TemporalDataPoint {
  final DateTime timestamp;
  final double force;
  final HandSelection hand;

  const TemporalDataPoint({
    required this.timestamp,
    required this.force,
    required this.hand,
  });
}

/// Statistics for a specific hand
class HandStatistics {
  final int totalPoints;
  final double minForce;
  final double maxForce;
  final double avgForce;
  final double medianForce;
  final double p90Force;
  final Duration significantForceDuration; // Time with force > 10kg

  const HandStatistics({
    required this.totalPoints,
    required this.minForce,
    required this.maxForce,
    required this.avgForce,
    required this.medianForce,
    required this.p90Force,
    required this.significantForceDuration,
  });

  factory HandStatistics.empty() => const HandStatistics(
        totalPoints: 0,
        minForce: 0.0,
        maxForce: 0.0,
        avgForce: 0.0,
        medianForce: 0.0,
        p90Force: 0.0,
        significantForceDuration: Duration.zero,
      );
}

/// Complete analysis of temporal data
class TemporalDataAnalysis {
  final int totalDataPoints;
  final Duration sessionDuration;
  final double frequencyHz;
  final List<TemporalDataPoint> leftHandData;
  final List<TemporalDataPoint> rightHandData;
  final HandStatistics leftHandStats;
  final HandStatistics rightHandStats;
  final bool isValid;

  const TemporalDataAnalysis({
    required this.totalDataPoints,
    required this.sessionDuration,
    required this.frequencyHz,
    required this.leftHandData,
    required this.rightHandData,
    required this.leftHandStats,
    required this.rightHandStats,
    required this.isValid,
  });

  factory TemporalDataAnalysis.empty() => const TemporalDataAnalysis(
        totalDataPoints: 0,
        sessionDuration: Duration.zero,
        frequencyHz: 0.0,
        leftHandData: [],
        rightHandData: [],
        leftHandStats: HandStatistics(
          totalPoints: 0,
          minForce: 0.0,
          maxForce: 0.0,
          avgForce: 0.0,
          medianForce: 0.0,
          p90Force: 0.0,
          significantForceDuration: Duration.zero,
        ),
        rightHandStats: HandStatistics(
          totalPoints: 0,
          minForce: 0.0,
          maxForce: 0.0,
          avgForce: 0.0,
          medianForce: 0.0,
          p90Force: 0.0,
          significantForceDuration: Duration.zero,
        ),
        isValid: false,
      );

  /// Get chart data points for visualization (downsampled if needed)
  List<TemporalDataPoint> getChartData({
    HandSelection? hand,
    int maxPoints = 1000,
  }) {
    List<TemporalDataPoint> data;
    
    if (hand == HandSelection.left) {
      data = leftHandData;
    } else if (hand == HandSelection.right) {
      data = rightHandData;
    } else {
      // Combine both hands
      data = [...leftHandData, ...rightHandData];
      data.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }

    if (data.length <= maxPoints) {
      return data;
    }

    // Downsample data by taking every nth point
    final step = data.length / maxPoints;
    final sampledData = <TemporalDataPoint>[];
    
    for (int i = 0; i < data.length; i += step.ceil()) {
      sampledData.add(data[i]);
    }

    return sampledData;
  }
}