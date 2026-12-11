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

  /// 1 s: the red "pull now" cue and its hint fading out after the first
  /// pull, slow enough to read as the screen calming down.
  static const Duration cueFade = Duration(seconds: 1);

  /// Network timeout (30 s).
  static const Duration timeout = Duration(seconds: 30);

  // Private constructor to prevent instantiation
  const AppDurations._();
}
