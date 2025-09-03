/// Enum representing available time intervals for chart display
enum ChartTimeInterval {
  oneSecond(1000, '1s'),
  fiveSeconds(5000, '5s'),
  tenSeconds(10000, '10s'),
  thirtySeconds(30000, '30s'),
  oneMinute(60000, '1min'),
  fiveMinutes(300000, '5min');

  const ChartTimeInterval(this.milliseconds, this.label);

  /// Duration in milliseconds
  final int milliseconds;
  
  /// Display label for UI
  final String label;

  /// Get all available intervals as a list
  static List<ChartTimeInterval> get allIntervals => ChartTimeInterval.values;

  /// Default interval (1 second)
  static ChartTimeInterval get defaultInterval => ChartTimeInterval.oneSecond;
}