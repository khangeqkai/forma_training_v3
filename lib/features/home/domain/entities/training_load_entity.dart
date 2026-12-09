/// Time spent hanging in structured training, for the Home "Last 7 days"
/// card.
class TrainingLoadEntity {
  const TrainingLoadEntity({
    required this.leftSeconds,
    required this.rightSeconds,
    required this.sessionCount,
    required this.weeklySeconds,
  });

  /// Seconds under load on the left hand in the last 7 days.
  final double leftSeconds;

  /// Seconds under load on the right hand in the last 7 days.
  final double rightSeconds;

  /// Training sessions completed in the last 7 days.
  final int sessionCount;

  /// Total seconds under load per 7-day window, oldest first; the last entry
  /// is the last 7 days.
  final List<double> weeklySeconds;

  double get totalSeconds => leftSeconds + rightSeconds;

  bool get hasAnyTraining => weeklySeconds.any((seconds) => seconds > 0);
}
