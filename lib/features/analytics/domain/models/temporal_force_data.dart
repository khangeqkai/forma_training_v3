import 'package:freezed_annotation/freezed_annotation.dart';
import '../services/temporal_data_decoder.dart';

part 'temporal_force_data.freezed.dart';
part 'temporal_force_data.g.dart';

/// Individual force measurement at a specific timestamp
@freezed
class TemporalForceData with _$TemporalForceData {
  const factory TemporalForceData({
    required double timestampMs,
    required HandSelection hand,
    required double force,
  }) = _TemporalForceData;

  factory TemporalForceData.fromJson(Map<String, dynamic> json) =>
      _$TemporalForceDataFromJson(json);
}

/// Summary statistics for temporal force data
@freezed
class TemporalDataSummary with _$TemporalDataSummary {
  const factory TemporalDataSummary({
    required int totalDataPoints,
    required int leftDataPoints,
    required int rightDataPoints,
    required double? maxLeft,
    required double? maxRight,
    required double? avgLeft,
    required double? avgRight,
    required double durationMs,
  }) = _TemporalDataSummary;
  
  factory TemporalDataSummary.fromJson(Map<String, dynamic> json) =>
      _$TemporalDataSummaryFromJson(json);
      
  factory TemporalDataSummary.empty() => const TemporalDataSummary(
    totalDataPoints: 0,
    leftDataPoints: 0,
    rightDataPoints: 0,
    maxLeft: null,
    maxRight: null,
    avgLeft: null,
    avgRight: null,
    durationMs: 0.0,
  );
}

extension TemporalDataSummaryX on TemporalDataSummary {
  /// Get duration in seconds
  double get durationSeconds => durationMs / 1000.0;
  
  /// Check if has any data
  bool get hasData => totalDataPoints > 0;
  
  /// Check if has left hand data
  bool get hasLeftData => leftDataPoints > 0;
  
  /// Check if has right hand data  
  bool get hasRightData => rightDataPoints > 0;
  
  /// Get formatted duration string
  String get formattedDuration {
    final seconds = durationSeconds;
    if (seconds < 60) {
      return '${seconds.toStringAsFixed(1)}s';
    } else {
      final minutes = (seconds / 60).floor();
      final remainingSeconds = seconds % 60;
      return '${minutes}m ${remainingSeconds.toStringAsFixed(1)}s';
    }
  }
}