import 'package:freezed_annotation/freezed_annotation.dart';

part 'temporal_force_data.freezed.dart';
part 'temporal_force_data.g.dart';

enum HandSelection {
  left,
  right,
}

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

/// Rest period data extracted from temporal session
@freezed  
class RestPeriodData with _$RestPeriodData {
  const factory RestPeriodData({
    required int durationSeconds,
    required DateTime startTime,
    required DateTime endTime,
  }) = _RestPeriodData;

  factory RestPeriodData.fromJson(Map<String, dynamic> json) =>
      _$RestPeriodDataFromJson(json);
}

/// Enhanced summary statistics with rest period analysis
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
    // NEW: Rest period analytics
    @Default([]) List<RestPeriodData> restPeriods,
    @Default(0) int totalRestSeconds,
    @Default(0) int effortPeriods,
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
    restPeriods: [],
    totalRestSeconds: 0,
    effortPeriods: 0,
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
    // Tenths first, then split, so 59.96 s is "1m 0.0s", not "60.0s".
    final tenths = (durationSeconds * 10).round();
    if (tenths < 600) {
      return '${(tenths / 10).toStringAsFixed(1)}s';
    }
    final minutes = tenths ~/ 600;
    final remainingSeconds = (tenths % 600) / 10;
    return '${minutes}m ${remainingSeconds.toStringAsFixed(1)}s';
  }
  
  // NEW: Rest period analysis methods
  
  /// Get effort to rest ratio (effort seconds / rest seconds)
  double get effortToRestRatio {
    if (totalRestSeconds == 0) return double.infinity;
    final effortSeconds = durationSeconds - totalRestSeconds;
    return effortSeconds / totalRestSeconds;
  }
  
  /// Get average rest duration in seconds
  double get averageRestDuration {
    if (restPeriods.isEmpty) return 0.0;
    return totalRestSeconds / restPeriods.length;
  }
  
  /// Get total effort time in seconds
  double get totalEffortSeconds => durationSeconds - totalRestSeconds;
  
  /// Get rest periods formatted as text
  String get restPeriodsFormatted {
    if (restPeriods.isEmpty) return 'No rest periods';
    final durations = restPeriods.map((r) => '${r.durationSeconds}s').join(', ');
    return 'Rest periods: $durations';
  }
  
  /// Check if session has rest period data
  bool get hasRestPeriods => restPeriods.isNotEmpty;
  
  /// Get effort/rest summary for display
  String get effortRestSummary {
    if (!hasRestPeriods) return 'Continuous effort session';
    final ratio = effortToRestRatio;
    return 'Effort:Rest = ${ratio.toStringAsFixed(1)}:1 ($effortPeriods efforts, ${restPeriods.length} rests)';
  }
}