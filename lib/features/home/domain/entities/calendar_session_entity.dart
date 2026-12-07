/// One saved session as the home calendar shows it.
class CalendarSessionEntity {
  /// When the session was saved, in the phone's local time.
  final DateTime completedAt;

  const CalendarSessionEntity({required this.completedAt});

  /// The local calendar day the session belongs to.
  DateTime get day =>
      DateTime(completedAt.year, completedAt.month, completedAt.day);
}
