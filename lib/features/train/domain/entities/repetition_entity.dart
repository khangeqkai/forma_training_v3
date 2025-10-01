import '../../../train/presentation/widgets/repetition_type_dialog.dart';

enum TargetPowerMode {
  percentMaxPull,
  manual,
  percentTodaysMaxPull,
}

class Repetition {
  final String id;
  final RepetitionType type;
  final int durationSeconds;
  final double? targetLoad; // null for rest

  Repetition({
    required this.id,
    required this.type,
    required this.durationSeconds,
    this.targetLoad,
  });
}
