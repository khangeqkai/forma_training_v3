import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart';
import 'package:forma_training/features/device/presentation/controllers/training_mode_controller.dart';
import 'package:forma_training/features/profile/presentation/controllers/profile_controller.dart';
import 'package:forma_training/features/train/domain/entities/training_common_enums.dart';
import 'package:forma_training/features/train/domain/entities/training_display_state_entity.dart';
import 'package:forma_training/features/train/domain/services/training_start_hand.dart';
import 'package:forma_training/features/train/presentation/train_strings.dart';
import 'package:forma_training/features/train/presentation/utils/training_screen_layout.dart';
import 'package:forma_training/features/train/presentation/widgets/hand_box.dart';
import 'package:forma_training/features/train/presentation/widgets/pull_hand_indicators.dart';
import 'package:forma_training/features/train/presentation/widgets/training_display_widget.dart';
import 'package:forma_training/features/train/presentation/widgets/training_title_overlay_widget.dart';

class _Metric extends ProfileController {
  @override
  ProfileState build() => const ProfileState(isMetricUnits: true);
}

class _Training extends TrainingModeController {
  _Training(this.initial);
  final TrainingModeState initial;
  @override
  TrainingModeState build() => initial;
}

TrainingModeState _state({double now = 0, double? left, double? right}) =>
    TrainingModeState(
      isTrainingActive: true,
      trainingType: 'max_pull',
      selectedHand: HandSelection.left,
      currentSession: left == null && right == null && now == 0
          ? null
          : TrainingSessionEntity(
              sessionId: 's',
              deviceId: 'd',
              startTime: DateTime(2026),
              currentValue: now,
              leftMaxValue: left ?? 0,
              rightMaxValue: right ?? 0,
            ),
    );

/// The max pull screen's title, hand boxes and readout, as the page stacks
/// them, on a phone of [size].
Future<ProviderContainer> _pump(WidgetTester tester, Size size,
    {TrainingModeState? state,
    String title = 'Max Pull',
    double textScale = 1}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      profileControllerProvider.overrideWith(_Metric.new),
      trainingModeControllerProvider
          .overrideWith(() => _Training(state ?? _state())),
    ],
    child: MaterialApp(
      theme: AppTheme.build(),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Stack(children: [
            TrainingTitleOverlayWidget(title: title, icon: Icons.timeline),
            const TrainingDisplayWidget(
              trainingMode: 'max_pull',
              currentValue: 12,
              hasReachedThreshold: true,
              forceState: TrainingDisplayState.activeReading,
            ),
            const PullHandIndicators(),
          ]),
        ),
      ),
    ),
  ));
  await tester.pump();
  return ProviderScope.containerOf(
      tester.element(find.byType(PullHandIndicators)));
}

void main() {
  group('hand boxes stay under the title', () {
    for (final size in const [
      Size(320, 568),
      Size(390, 560),
      Size(390, 700),
      Size(390, 844),
      Size(430, 932),
    ]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()}',
          (tester) async {
        await _pump(tester, size);
        final title = tester.getRect(find.text('Max Pull'));
        final box = tester.getRect(find.byType(HandBoxFrame).first);
        final readout = tester.getRect(find
            .descendant(
                of: find.byType(TrainingDisplayWidget),
                matching: find.byType(AnimatedOpacity))
            .first);

        // The gap is md, scaled down on a small phone; never touching
        expect(box.top - title.bottom, greaterThanOrEqualTo(AppSpacing.sm),
            reason: 'boxes start under the title');
        expect(readout.top - box.bottom, greaterThanOrEqualTo(AppSpacing.sm),
            reason: 'readout starts under the boxes');
        expect(box.height,
            greaterThanOrEqualTo(AppComponentSizes.handContainerMin * 0.85));
        if (size.height >= 844) {
          expect(box.height,
              greaterThanOrEqualTo(AppComponentSizes.handContainer));
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('large phone text and long names overlap nothing', () {
    const longName = 'Half crimp repeaters 7 on 3 off, 20 mm edge';

    Rect readoutBox(WidgetTester tester) => tester.getRect(find
        .descendant(
            of: find.byType(TrainingDisplayWidget),
            matching: find.byType(AnimatedOpacity))
        .first);

    for (final scale in const [1.0, 1.3, 2.0]) {
      testWidgets('text at ${(scale * 100).toInt()}%', (tester) async {
        await _pump(tester, const Size(360, 740),
            title: longName, textScale: scale);
        final title = tester.getRect(find.text(longName));
        final box = tester.getRect(find.byType(HandBoxFrame).first);
        final number = tester.getRect(find.text('12.0'));
        final unit = tester.getRect(find.text('KG'));

        expect(box.top, greaterThanOrEqualTo(title.bottom),
            reason: 'the title stays one line, above the boxes');
        expect(number.right, lessThanOrEqualTo(unit.left),
            reason: 'the number and its unit never overlap');
        expect(readoutBox(tester).height,
            closeTo(TrainingScreenLayout.readoutHeight, 0.01),
            reason: 'the chart is placed under a box of this height');
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('a hand that has not pulled shows a dash, not a number',
      (tester) async {
    await _pump(tester, const Size(390, 844), state: _state(left: 24.6));
    expect(find.text('24.6'), findsOneWidget);
    expect(find.text(TrainStrings.noPullYet), findsOneWidget);
    expect(find.text(TrainStrings.handBestCaption(TrainStrings.unitKg)),
        findsNWidgets(2));
  });

  testWidgets('tapping a box switches hand', (tester) async {
    final container = await _pump(tester, const Size(390, 844));
    await tester.tap(find.byType(HandBoxFrame).last);
    await tester.pump();
    expect(container.read(trainingModeControllerProvider).selectedHand,
        HandSelection.right);
  });

  testWidgets('no switch mid-pull: the user is told to let go', (tester) async {
    final container =
        await _pump(tester, const Size(390, 844), state: _state(now: 18));
    await tester.tap(find.byType(HandBoxFrame).last);
    await tester.pump();
    expect(container.read(trainingModeControllerProvider).selectedHand,
        HandSelection.left);
    expect(find.text(TrainStrings.letGoToSwitchHand), findsOneWidget);
  });

  test('each mode starts on its own hand', () {
    expect(trainingStartHand('max_pull', TargetHands.left), HandSelection.left);
    expect(
        trainingStartHand('max_pull', TargetHands.both), HandSelection.right);
    expect(trainingStartHand('max_pull', null), HandSelection.right);
    expect(trainingStartHand('playground', null), HandSelection.left);
    expect(trainingStartHand('structured_training', null), isNull);
  });
}
