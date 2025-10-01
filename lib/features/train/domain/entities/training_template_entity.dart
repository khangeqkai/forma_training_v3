import 'repetition_entity.dart';

/// Represents a predefined training template with specific parameters
class TrainingTemplateEntity {
  final String name;
  final String description;
  final double loadPercentage;
  final int hangDurationSeconds;
  final int restBetweenRepsSeconds;
  final int repsPerSet;
  final int restBetweenSetsSeconds;
  final int sets;
  final String tip;

  const TrainingTemplateEntity({
    required this.name,
    required this.description,
    required this.loadPercentage,
    required this.hangDurationSeconds,
    required this.restBetweenRepsSeconds,
    required this.repsPerSet,
    required this.restBetweenSetsSeconds,
    required this.sets,
    required this.tip,
  });

  /// Generate repetitions list from template parameters
  /// Alternates between left/right hands
  List<RepetitionEntity> generateRepetitions() {
    final List<RepetitionEntity> repetitions = [];
    int repCounter = 0;

    for (int set = 0; set < sets; set++) {
      // Add reps for this set
      for (int rep = 0; rep < repsPerSet; rep++) {
        // Alternate between left and right
        final type = repCounter % 2 == 0 ? RepetitionType.left : RepetitionType.right;

        repetitions.add(RepetitionEntity(
          id: 'rep_${repetitions.length}',
          type: type,
          durationSeconds: hangDurationSeconds,
          targetLoad: loadPercentage,
        ));

        // Add rest between reps (except after last rep in set)
        if (rep < repsPerSet - 1) {
          repetitions.add(RepetitionEntity(
            id: 'rep_${repetitions.length}',
            type: RepetitionType.rest,
            durationSeconds: restBetweenRepsSeconds,
            targetLoad: null,
          ));
        }

        repCounter++;
      }

      // Add rest between sets (except after last set)
      if (set < sets - 1) {
        repetitions.add(RepetitionEntity(
          id: 'rep_${repetitions.length}',
          type: RepetitionType.rest,
          durationSeconds: restBetweenSetsSeconds,
          targetLoad: null,
        ));
      }
    }

    return repetitions;
  }

  /// Predefined training templates
  static const TrainingTemplateEntity maxStrength = TrainingTemplateEntity(
    name: 'Max Strength',
    description: 'Very taxing, focus on raw force output',
    loadPercentage: 90.0,
    hangDurationSeconds: 10,
    restBetweenRepsSeconds: 60,
    repsPerSet: 5,
    restBetweenSetsSeconds: 180, // 3 min
    sets: 3,
    tip: '👉 Very taxing, focus on raw force output.',
  );

  static const TrainingTemplateEntity power = TrainingTemplateEntity(
    name: 'Power',
    description: 'Focused on quick recruitment and short recovery',
    loadPercentage: 80.0,
    hangDurationSeconds: 7,
    restBetweenRepsSeconds: 25,
    repsPerSet: 6,
    restBetweenSetsSeconds: 120, // 2 min
    sets: 3,
    tip: '👉 Focused on quick recruitment and short recovery.',
  );

  static const TrainingTemplateEntity endurance = TrainingTemplateEntity(
    name: 'Endurance',
    description: 'Teaches forearms to tolerate sustained load',
    loadPercentage: 40.0,
    hangDurationSeconds: 30,
    restBetweenRepsSeconds: 30,
    repsPerSet: 6,
    restBetweenSetsSeconds: 120, // 2 min
    sets: 3,
    tip: '👉 Teaches forearms to tolerate sustained load.',
  );

  static const TrainingTemplateEntity powerEndurance = TrainingTemplateEntity(
    name: 'Power Endurance',
    description: 'Mimics sequences of hard moves with short rests',
    loadPercentage: 65.0,
    hangDurationSeconds: 15,
    restBetweenRepsSeconds: 10,
    repsPerSet: 8,
    restBetweenSetsSeconds: 180, // 3 min
    sets: 2,
    tip: '👉 Mimics sequences of hard moves with short rests.',
  );

  /// Get all available templates
  static List<TrainingTemplateEntity> getAllTemplates() {
    return [
      maxStrength,
      power,
      endurance,
      powerEndurance,
    ];
  }
}
