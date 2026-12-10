import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forma_training/features/auth/domain/entities/auth_state.dart';
import 'package:forma_training/features/auth/presentation/controllers/auth_controller.dart';
import 'package:forma_training/features/device/domain/entities/device_connection_state.dart';
import 'package:forma_training/features/device/presentation/controllers/device_controller.dart';
import 'package:forma_training/features/navigation/domain/entities/navigation_state.dart';
import 'package:forma_training/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/entities/training_profile_entity.dart';
import 'package:forma_training/features/train/domain/entities/training_template_entity.dart';
import 'package:forma_training/features/train/presentation/controllers/training_profile_controller.dart';
import 'package:forma_training/features/training_devices/domain/entities/training_device_entity.dart';
import 'package:forma_training/features/training_devices/presentation/controllers/training_device_controller.dart';

/// Fakes for rendering the Train tab (the workout list) without a backend:
/// no signed-in user (so nothing loads), the built-in templates as workouts
/// on one device, and no device connected.

const fakeDeviceId = 'device-1';

final _created = DateTime(2026, 12, 1);

TrainingProfileEntity workoutFrom(TrainingTemplateEntity template) =>
    TrainingProfileEntity(
      id: template.name,
      userId: 'user-1',
      name: template.name,
      deviceId: fakeDeviceId,
      targetPowerMode: TargetPowerMode.manual,
      sets: template.generateSets(),
      createdAt: _created,
      updatedAt: _created,
    );

class FakeAuthController extends AuthController {
  @override
  AuthState build() => const AuthState();
}

class FakeDeviceController extends DeviceController {
  @override
  DeviceConnectionState build() => const DeviceConnectionState();
}

class FakeTrainingDeviceController extends TrainingDeviceController {
  @override
  TrainingDeviceState build() => TrainingDeviceState(devices: [
        TrainingDeviceEntity(
          id: fakeDeviceId,
          userId: 'user-1',
          sizeMm: 20,
          nickname: 'Forma',
          color: const Color(0xFFFF6B35),
          createdAt: _created,
          updatedAt: _created,
        ),
      ]);
}

class FakeTrainingProfileController extends TrainingProfileController {
  FakeTrainingProfileController(this.workouts);

  final List<TrainingProfileEntity> workouts;

  @override
  TrainingProfileState build() =>
      TrainingProfileState(profiles: workouts, hasLoaded: true);
}

class FakeNavigationController extends NavigationController {
  FakeNavigationController(this.tab);

  final AppTab tab;

  @override
  NavigationState build() => NavigationState(currentTab: tab);
}

/// Overrides that put the app on [tab] with the template workouts listed.
List<Override> trainTabOverrides({AppTab tab = AppTab.train}) => [
      authControllerProvider.overrideWith(FakeAuthController.new),
      deviceControllerProvider.overrideWith(FakeDeviceController.new),
      trainingDeviceControllerProvider
          .overrideWith(FakeTrainingDeviceController.new),
      trainingProfileControllerProvider.overrideWith(
        () => FakeTrainingProfileController([
          for (final template in TrainingTemplateEntity.getAllTemplates())
            workoutFrom(template),
        ]),
      ),
      navigationControllerProvider
          .overrideWith(() => FakeNavigationController(tab)),
    ];
