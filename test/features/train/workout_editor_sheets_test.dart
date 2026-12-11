import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/services/repetition_batch.dart';
import 'package:forma_training/features/train/presentation/train_strings.dart';
import 'package:forma_training/features/train/presentation/widgets/bulk_edit_sheet.dart';
import 'package:forma_training/features/train/presentation/widgets/repetition_sheet.dart';

/// Opens [sheet] on a 390×844 phone and returns what it pops.
Future<({Future<T?> popped})> _open<T>(
    WidgetTester tester, Widget sheet) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late BuildContext page;
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(),
    home: Builder(builder: (context) {
      page = context;
      return const Scaffold();
    }),
  ));
  final result =
      showCupertinoModalPopup<T>(context: page, builder: (_) => sheet);
  await tester.pumpAndSettle();
  return (popped: result);
}

void main() {
  Future<void> tapMore(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.byTooltip(TrainStrings.more));
      await tester.pumpAndSettle();
    }
  }

  Future<void> pick(WidgetTester tester, String chip) async {
    await tester.tap(find.text(chip));
    await tester.pumpAndSettle();
  }

  final leftThenRight = TrainStrings.orderOneThenOther(
      TrainStrings.leftHandLabel, TrainStrings.rightHandLabel);

  testWidgets('kg: switch each rep counts reps per hand, each its own target',
      (tester) async {
    final result = await _open<List<RepetitionEntity>>(
      tester,
      const RepetitionSheet.add(
        isPercentageMode: false,
        start: NextRepStart(
          hand: RepetitionType.right,
          holdSeconds: 7,
          leftTarget: 24,
          rightTarget: 22,
          restBetweenSeconds: 25,
        ),
      ),
    );
    // Opens on one hand: one target wheel
    expect(find.text(TrainStrings.targetKgWheel), findsOneWidget);
    await pick(tester, TrainStrings.orderAlternate);
    expect(find.text(TrainStrings.targetLeftKgWheel), findsOneWidget);
    expect(find.text(TrainStrings.targetRightKgWheel), findsOneWidget);
    expect(find.text(TrainStrings.repsPerHand), findsOneWidget);
    await tapMore(tester, 1);
    expect(find.text('Left and right, 2 times · 25 s rest between'),
        findsOneWidget);
    await tester.tap(find.text(TrainStrings.addReps(4, 3)));
    await tester.pumpAndSettle();

    final reps = (await result.popped)!;
    expect(reps.map((r) => r.type), [
      RepetitionType.right,
      RepetitionType.rest,
      RepetitionType.left,
      RepetitionType.rest,
      RepetitionType.right,
      RepetitionType.rest,
      RepetitionType.left,
    ]);
    expect(reps.map((r) => r.targetLoad), [22, null, 24, null, 22, null, 24]);
  });

  testWidgets('the + stays put when the several-rep rows appear',
      (tester) async {
    await _open<List<RepetitionEntity>>(
      tester,
      const RepetitionSheet.add(
        isPercentageMode: true,
        start: NextRepStart(hand: RepetitionType.left),
      ),
    );
    final more = find.byTooltip(TrainStrings.more);
    final before = tester.getCenter(more);
    await tapMore(tester, 1);
    expect(find.text(TrainStrings.restBetween), findsOneWidget);
    expect(tester.getCenter(more), before);
    await pick(tester, leftThenRight);
    expect(tester.getCenter(more), before);
  });

  testWidgets('left, then right: 1 is L R, 3 is L L L R R R', (tester) async {
    final result = await _open<List<RepetitionEntity>>(
      tester,
      const RepetitionSheet.add(
        isPercentageMode: false,
        start: NextRepStart(
          hand: RepetitionType.left,
          holdSeconds: 7,
          leftTarget: 24,
          rightTarget: 22,
        ),
      ),
    );
    await pick(tester, leftThenRight);
    expect(find.text('1 left, then 1 right'), findsOneWidget);
    expect(find.text(TrainStrings.addReps(2, 0)), findsOneWidget);
    await tapMore(tester, 2);
    expect(find.text('3 left, then 3 right'), findsOneWidget);
    // Both hands train: each keeps its own target wheel
    expect(find.text(TrainStrings.targetLeftKgWheel), findsOneWidget);
    expect(find.text(TrainStrings.targetRightKgWheel), findsOneWidget);
    await tester.tap(find.text(TrainStrings.addReps(6, 0)));
    await tester.pumpAndSettle();

    final reps = (await result.popped)!;
    expect(reps.map((r) => r.type), [
      RepetitionType.left,
      RepetitionType.left,
      RepetitionType.left,
      RepetitionType.right,
      RepetitionType.right,
      RepetitionType.right,
    ]);
    expect(reps.map((r) => r.targetLoad), [24, 24, 24, 22, 22, 22]);
  });

  testWidgets('kg: one hand only has one target wheel and counts reps',
      (tester) async {
    final result = await _open<List<RepetitionEntity>>(
      tester,
      const RepetitionSheet.add(
        isPercentageMode: false,
        start: NextRepStart(hand: RepetitionType.right, leftTarget: 24),
      ),
    );
    await tapMore(tester, 2);
    expect(find.text(TrainStrings.reps), findsOneWidget);
    expect(find.text('3 right'), findsOneWidget);
    expect(find.text(TrainStrings.targetKgWheel), findsOneWidget);
    expect(find.text(TrainStrings.targetLeftKgWheel), findsNothing);
    await tester.tap(find.text(TrainStrings.addReps(3, 0)));
    await tester.pumpAndSettle();
    final reps = (await result.popped)!;
    expect(reps.map((r) => r.type), List.filled(3, RepetitionType.right));
  });

  testWidgets('%: opens on one hand, one rep', (tester) async {
    final result = await _open<List<RepetitionEntity>>(
      tester,
      const RepetitionSheet.add(
        isPercentageMode: true,
        start: NextRepStart(hand: RepetitionType.left),
      ),
    );
    final leftOnly = tester.widget<ChoiceChip>(find.widgetWithText(
        ChoiceChip, TrainStrings.orderSameHand(TrainStrings.leftHandLabel)));
    expect(leftOnly.selected, isTrue);
    expect(find.text(TrainStrings.restBetween), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, TrainStrings.addRep));
    await tester.pumpAndSettle();
    final reps = (await result.popped)!;
    expect(reps.single.type, RepetitionType.left);
    expect(reps.single.targetLoad, 50);
  });

  testWidgets('bulk edit: mixed values stay unless a wheel moves',
      (tester) async {
    final result = await _open<RepetitionEdit>(
      tester,
      const BulkEditSheet(
        isPercentageMode: true,
        reps: [
          RepetitionEntity(
              id: 'a',
              type: RepetitionType.left,
              durationSeconds: 7,
              targetLoad: 80),
          RepetitionEntity(
              id: 'b',
              type: RepetitionType.right,
              durationSeconds: 10,
              targetLoad: 80),
        ],
      ),
    );
    expect(find.text(TrainStrings.mixed), findsOneWidget);
    expect(find.text(TrainStrings.mixedHint), findsOneWidget);
    // Nothing moved: nothing to change
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    // Move the target wheel up one: 80 % → 81 %
    final targetWheel = find.byType(CupertinoPicker).at(1);
    await tester.drag(targetWheel, const Offset(0, -40));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    final edit = (await result.popped)!;
    expect(edit.holdSeconds, isNull);
    expect(edit.targetLoad, 81);
  });
}
