/// Reads and writes times kept as text in the local (PowerSync) database.
///
/// Two conventions exist in stored data, and both must keep working because
/// builds already in use keep writing them:
///
/// - **UTC instants** (max pull sessions): written by SQLite `datetime()` as
///   `YYYY-MM-DD HH:MM:SS` in UTC with no zone marker; after a sync round
///   trip PowerSync rewrites them as `YYYY-MM-DD HH:MM:SS.sssZ`. Both are the
///   same UTC instant.
/// - **Wall-clock times** (structured training): written as the device's
///   local time with no zone marker. The server stores that as if it were
///   UTC, so after a sync it comes back with a `Z`. The digits are the local
///   time the session happened; the `Z` is not true.
class StoredTime {
  StoredTime._();

  static final RegExp _zone = RegExp(r'(Z|[+-]\d\d(:?\d\d)?)$');

  /// Parses a stored UTC instant (either form) as local time.
  static DateTime parseUtcInstant(String text) {
    final utc = DateTime.parse(_hasZone(text) ? text : '${text}Z');
    return utc.toLocal();
  }

  /// Parses a stored wall-clock time, ignoring any zone marker, as local
  /// time with the same digits.
  static DateTime parseWallClock(String text) {
    if (!_hasZone(text)) return DateTime.parse(text);
    final withoutZone = text.substring(0, _timePartStart(text)) +
        text.substring(_timePartStart(text)).replaceFirst(_zone, '');
    return DateTime.parse(withoutZone);
  }

  /// Writes an instant in the UTC form SQLite and Postgres both read
  /// unambiguously (ISO 8601 with `Z`).
  static String formatUtcInstant(DateTime time) =>
      time.toUtc().toIso8601String();

  /// The zone marker can only follow the time, never the date (whose
  /// `-MM-DD` would otherwise look like an offset).
  static bool _hasZone(String text) =>
      _zone.hasMatch(text.substring(_timePartStart(text)));

  static int _timePartStart(String text) => text.length > 10 ? 10 : text.length;
}
