import 'dart:ui';

/// Blur strengths for frosted glass.
abstract final class AppBlur {
  /// Frosted glass cards and dialogs.
  static const double glass = 17.5;

  /// Tinted glass: a light blur behind a dark tint.
  static const double tint = 2.5;

  /// The page behind an open dialog.
  static const double backdrop = 10;
}

/// Drop shadows: a blur and how far the shadow falls. Colours stay at the
/// call site (`colorScheme.shadow` or a glow colour, with an `AppOpacity`).
abstract final class AppShadow {
  /// Small marks: colour swatches, selected dots.
  static const double smallBlur = 4;
  static const Offset smallOffset = Offset(0, 2);

  /// Floating buttons: the bottom bar.
  static const double floatingBlur = 8;
  static const double floatingDrop = 4;
  static const Offset floatingOffset = Offset(0, floatingDrop);

  /// Lifted things: a dragged row, the Train pill.
  static const double raisedBlur = 16;
  static const Offset raisedOffset = Offset(0, 4);

  /// A soft glow under an active element: the active hand box, the resume
  /// countdown.
  static const double glowBlur = 24;
  static const Offset glowOffset = Offset(0, 8);
}
