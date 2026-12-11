import '../entities/repetition_entity.dart';

class RepetitionFormatService {
  static String getTargetPowerString(TargetPowerMode mode) {
    switch (mode) {
      case TargetPowerMode.percentMaxPull:
        return '% of max pull';
      case TargetPowerMode.manual:
        return 'Fixed kg';
      case TargetPowerMode.percentTodaysMaxPull:
        return "% of today's max";
    }
  }

  static String getRepetitionTypeString(RepetitionType type) {
    switch (type) {
      case RepetitionType.left:
        return 'Left';
      case RepetitionType.right:
        return 'Right';
      case RepetitionType.rest:
        return 'Rest';
    }
  }

  static String getRepetitionSubtitle(
    Repetition repetition,
    TargetPowerMode targetPowerMode,
  ) {
    final duration = '${repetition.durationSeconds}s';

    if (repetition.targetLoad == null) {
      return duration;
    }

    final loadStr = targetPowerMode == TargetPowerMode.manual
        ? '${repetition.targetLoad} kg'
        : '${repetition.targetLoad}%';

    return '$duration • $loadStr';
  }

  /// A rep's target as shown in the editor: "90%" or "35.5 kg"; a whole
  /// number has no decimals.
  static String formatTarget(double load, TargetPowerMode mode) {
    final text = load == load.roundToDouble()
        ? load.round().toString()
        : load.toStringAsFixed(1);
    return mode == TargetPowerMode.manual ? '$text kg' : '$text%';
  }

  static int calculateTotalDuration(List<Repetition> repetitions) {
    return repetitions.fold(0, (sum, rep) => sum + rep.durationSeconds);
  }

  static String formatTotalDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '~${minutes}m ${seconds}s';
  }
}
