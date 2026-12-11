/// Motion and timing.
///
/// Every UI animation takes one of the three motion steps. Timers that are
/// not animations (debounces, polling, waits) are named constants where they
/// are used.
class AppDurations {
  /// 150 ms: small state changes (a button's fill, a banner, a fade out).
  static const Duration fast = Duration(milliseconds: 150);

  /// 300 ms: things that enter or move (dialogs, tab switch, cards).
  static const Duration medium = Duration(milliseconds: 300);

  /// 500 ms: large or slow changes (the hold zone background).
  static const Duration slow = Duration(milliseconds: 500);

  /// 120 ms: the wait between one card arriving and the next, so a page's
  /// cards come in one after another, top to bottom (`Arrive`).
  static const Duration stagger = Duration(milliseconds: 120);

  /// 1.2 s: one sweep of the shimmer over a loading card's placeholder
  /// (`InsightPlaceholder`), slow enough to read as waiting, not alarm.
  static const Duration shimmer = Duration(milliseconds: 1200);

  /// 1 s: the red "pull now" cue and its hint fading out after the first
  /// pull, slow enough to read as the screen calming down.
  static const Duration cueFade = Duration(seconds: 1);

  /// Network timeout (30 s).
  static const Duration timeout = Duration(seconds: 30);

  // Private constructor to prevent instantiation
  const AppDurations._();
}
