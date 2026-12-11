import 'package:intl/intl.dart';

import '../../domain/entities/stats_entities.dart';
import '../stats_strings.dart';

/// Formats the stats' numbers for display.
class StatsFormat {
  const StatsFormat._();

  /// A long duration as number and unit pairs: 45 s, 42 min, 3 h 12 min.
  static List<(String, String)> durationParts(double seconds) {
    final total = seconds.round();
    if (total < 60) return [('$total', 's')];
    final minutes = (total / 60).round();
    if (minutes < 60) return [('$minutes', 'min')];
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return [('$hours', 'h'), if (rest > 0) ('$rest', 'min')];
  }

  /// "3 h 12 min"
  static String duration(double seconds) =>
      durationParts(seconds).map((part) => '${part.$1} ${part.$2}').join(' ');

  /// "4%", from a signed percentage; the sign is said in words.
  static String percent(double value) => '${value.abs().round()}%';

  /// "2 Dec", with the year when it is not this year.
  static String date(DateTime date, DateTime now) => date.year == now.year
      ? DateFormat('d MMM').format(date)
      : DateFormat('d MMM y').format(date);

  static String dayPart(DayPart part) => switch (part) {
        DayPart.morning => StatsStrings.morning,
        DayPart.midday => StatsStrings.midday,
        DayPart.afternoon => StatsStrings.afternoon,
        DayPart.evening => StatsStrings.evening,
        DayPart.night => StatsStrings.night,
      };

  static String weekday(int weekday) =>
      StatsStrings.weekdayNames[weekday - DateTime.monday];
}
