// Shared enums used across training features

/// Target hands configuration for training
enum TargetHands {
  left,
  right,
  both;

  String get displayName {
    switch (this) {
      case TargetHands.left:
        return 'Left Hand';
      case TargetHands.right:
        return 'Right Hand';
      case TargetHands.both:
        return 'Both Hands';
    }
  }
}

/// Power/force target mode for training
enum PowerMode {
  percentage,
  absolute,
  manual;

  String get displayName {
    switch (this) {
      case PowerMode.percentage:
        return '% of Max Pull';
      case PowerMode.absolute:
        return 'Absolute (kg)';
      case PowerMode.manual:
        return 'Manual (kg)';
    }
  }
}

/// Set configuration for training programs
class SetConfig {
  final int reps;
  final int power;
  final int holdDuration;
  final int restBetweenReps;
  final int restBetweenSets;

  const SetConfig({
    required this.reps,
    required this.power,
    this.holdDuration = 0,
    this.restBetweenReps = 0,
    this.restBetweenSets = 0,
  });

  SetConfig copyWith({
    int? reps,
    int? power,
    int? holdDuration,
    int? restBetweenReps,
    int? restBetweenSets,
  }) {
    return SetConfig(
      reps: reps ?? this.reps,
      power: power ?? this.power,
      holdDuration: holdDuration ?? this.holdDuration,
      restBetweenReps: restBetweenReps ?? this.restBetweenReps,
      restBetweenSets: restBetweenSets ?? this.restBetweenSets,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetConfig &&
        other.reps == reps &&
        other.power == power &&
        other.holdDuration == holdDuration &&
        other.restBetweenReps == restBetweenReps &&
        other.restBetweenSets == restBetweenSets;
  }

  @override
  int get hashCode {
    return Object.hash(reps, power, holdDuration, restBetweenReps, restBetweenSets);
  }
}
