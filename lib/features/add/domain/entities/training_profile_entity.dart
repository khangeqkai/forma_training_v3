import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'training_profile_entity.freezed.dart';

@freezed
class TrainingProfileEntity with _$TrainingProfileEntity {
  const factory TrainingProfileEntity({
    required String id,
    required String title,
    required String description,
    required IconData icon,
    required int order,
    required TrainingProfileAction action,
  }) = _TrainingProfileEntity;

  const TrainingProfileEntity._();

  /// Default training profiles in their original order
  static List<TrainingProfileEntity> get defaultProfiles => [
    const TrainingProfileEntity(
      id: 'playground',
      title: 'Playground',
      description: 'Have a muck around.',
      icon: Icons.accessibility_new,
      order: 0,
      action: TrainingProfileAction.navigateToPlayground,
    ),
    const TrainingProfileEntity(
      id: 'benchmarks',
      title: 'Benchmarks',
      description: 'Measure your performance.',
      icon: Icons.speed,
      order: 1,
      action: TrainingProfileAction.navigateToBenchmarks,
    ),
    const TrainingProfileEntity(
      id: 'trainings',
      title: 'Endurance Training',
      description: 'Build finger strength.',
      icon: Icons.fitness_center,
      order: 2,
      action: TrainingProfileAction.navigateToEnduranceTraining,
    ),
    const TrainingProfileEntity(
      id: 'training',
      title: 'Training',
      description: 'Structured training programs.',
      icon: Icons.timeline,
      order: 3,
      action: TrainingProfileAction.navigateToTraining,
    ),
  ];

  /// Create a copy with updated order
  TrainingProfileEntity withOrder(int newOrder) {
    return copyWith(order: newOrder);
  }
}

/// Available actions for training profiles
enum TrainingProfileAction {
  navigateToPlayground,
  navigateToBenchmarks,
  navigateToEnduranceTraining,
  navigateToTraining,
}

/// Extension to get training type string from action
extension TrainingProfileActionExtension on TrainingProfileAction {
  String get trainingType {
    switch (this) {
      case TrainingProfileAction.navigateToPlayground:
        return 'playground';
      case TrainingProfileAction.navigateToBenchmarks:
        return 'benchmarks';
      case TrainingProfileAction.navigateToEnduranceTraining:
        return 'endurance_training';
      case TrainingProfileAction.navigateToTraining:
        return 'training';
    }
  }
}