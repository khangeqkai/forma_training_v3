import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart';
import 'package:forma_training/features/device/presentation/controllers/training_mode_controller.dart';
import 'package:forma_training/features/profile/presentation/controllers/profile_controller.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/entities/set_entity.dart';
import 'package:forma_training/features/train/domain/entities/training_profile_entity.dart';
import 'package:forma_training/features/train/domain/entities/training_session_state_entity.dart';
import 'package:forma_training/features/train/presentation/controllers/training_session_controller.dart';
import 'package:forma_training/features/train/presentation/services/training_animation_service.dart';
import 'package:forma_training/features/train/presentation/widgets/structured_training_display_widget.dart';
import 'package:forma_training/features/train/presentation/widgets/structured_training_session_content.dart';

class _Metric extends ProfileController {
  @override
  ProfileState build() => const ProfileState(isMetricUnits: true);
}

class _Training extends TrainingModeController {
  @override
  TrainingModeState build() => TrainingModeState(
        isTrainingActive: true,
        trainingType: 'structured_training',
        selectedHand: HandSelection.left,
        currentSession: TrainingSessionEntity(
          sessionId: 's',
          deviceId: 'd',
          startTime: DateTime(2026),
          currentValue: 0.3,
        ),
      );
}

const _reps = [
  RepetitionEntity(
      id: 'h1', type: RepetitionType.left, durationSeconds: 7, targetLoad: 20),
  RepetitionEntity(id: 'r1', type: RepetitionType.rest, durationSeconds: 30),
  RepetitionEntity(
      id: 'h2', type: RepetitionType.right, durationSeconds: 7, targetLoad: 20),
];

final _profile = TrainingProfileEntity(
  id: 'p',
  userId: 'u',
  name: 'New workout',
  deviceId: 'd',
  targetPowerMode: TargetPowerMode.manual,
  sets: const [SetEntity(id: 's1', repetitions: _reps, orderIndex: 0)],
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  Future<ProviderContainer> pump(WidgetTester tester,
      TrainingSessionStateEntity Function(TrainingSessionStateEntity) seed,
      {double textScale = 1}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = ProviderContainer(overrides: [
      profileControllerProvider.overrideWith(_Metric.new),
      trainingModeControllerProvider.overrideWith(_Training.new),
    ]);
    addTearDown(container.dispose);
    final controller =
        container.read(trainingSessionControllerProvider('p').notifier);
    controller.state = seed(controller.state.copyWith(
      repetitions: _reps,
      isActive: true,
      shouldShowInitialPull: false,
    ));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(
          body: StructuredTrainingSessionContent(
            profile: _profile,
            hasReachedThreshold: true,
            chartBottomPadding: 96,
            animationService: TrainingAnimationService(),
          ),
        ),
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return container;
  }

  final states = <String, TrainingSessionStateEntity Function(TrainingSessionStateEntity)>{
    'rest': (s) => s.copyWith(
        currentRepIndex: 1, isInRestPhase: true, remainingRestTime: 10),
    'rest final count': (s) => s.copyWith(
        currentRepIndex: 1, isInRestPhase: true, remainingRestTime: 2),
    'hold': (s) => s.copyWith(
        currentRepIndex: 0, isInHoldPhase: true, remainingHoldTime: 5),
    'down': (s) => s.copyWith(currentRepIndex: 0, isShowingDown: true),
  };

  for (final MapEntry(key: name, value: seed) in states.entries) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('$name renders at text ${scale}x', (tester) async {
        await pump(tester, seed, textScale: scale);
        expect(tester.takeException(), isNull);
        expect(find.byType(ErrorWidget), findsNothing);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  // A rebuild animates the box; its gradient border must not be animated
  // (BoxBorder.lerp throws, and a release build shows a grey error box).
  testWidgets('the rest countdown ticks down to the white final count',
      (tester) async {
    final container = await pump(tester, states['rest']!);
    final controller =
        container.read(trainingSessionControllerProvider('p').notifier);
    for (var left = 9; left >= 1; left--) {
      controller.updateRemainingRestTime(left);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: '$left s left');
    }
    expect(
        find.descendant(
            of: find.byType(StructuredTrainingDisplayWidget),
            matching: find.text('1')),
        findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
