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
  testWidgets('kg: several reps switching hands, each hand its own target',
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
    // One target wheel until there are several reps
    expect(find.text(TrainStrings.targetKgWheel), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip(TrainStrings.more));
      await tester.pumpAndSettle();
    }
    expect(find.text(TrainStrings.targetLeftKgWheel), findsOneWidget);
    expect(find.text(TrainStrings.targetRightKgWheel), findsOneWidget);
    await tester.tap(find.text(TrainStrings.addReps(3, 2)));
    await tester.pumpAndSettle();

    final reps = (await result.popped)!;
    expect(reps.map((r) => r.type), [
      RepetitionType.right,
      RepetitionType.rest,
      RepetitionType.left,
      RepetitionType.rest,
      RepetitionType.right,
    ]);
    expect(reps.map((r) => r.targetLoad), [22, null, 24, null, 22]);
    expect(reps.map((r) => r.durationSeconds), [7, 25, 7, 25, 7]);
  });

  testWidgets('the + on How many stays put when the several-rep rows appear',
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
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.text(TrainStrings.orderAlternate), findsOneWidget);
    expect(tester.getCenter(more), before);
  });

  testWidgets('kg: one hand, then the other', (tester) async {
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
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip(TrainStrings.more));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(TrainStrings.orderOneThenOther(
        TrainStrings.leftHandLabel, TrainStrings.rightHandLabel)));
    await tester.pumpAndSettle();
    expect(find.text('Adds L · L · R · R'), findsOneWidget);
    // Both hands train: each keeps its own target wheel
    expect(find.text(TrainStrings.targetLeftKgWheel), findsOneWidget);
    expect(find.text(TrainStrings.targetRightKgWheel), findsOneWidget);
    await tester.tap(find.text(TrainStrings.addReps(4, 0)));
    await tester.pumpAndSettle();

    final reps = (await result.popped)!;
    expect(reps.map((r) => r.type), [
      RepetitionType.left,
      RepetitionType.left,
      RepetitionType.right,
      RepetitionType.right,
    ]);
    expect(reps.map((r) => r.targetLoad), [24, 24, 22, 22]);
  });

  testWidgets('kg: one hand only has one target wheel', (tester) async {
    await _open<List<RepetitionEntity>>(
      tester,
      const RepetitionSheet.add(
        isPercentageMode: false,
        start: NextRepStart(hand: RepetitionType.right, leftTarget: 24),
      ),
    );
    await tester.tap(find.byTooltip(TrainStrings.more));
    await tester.pumpAndSettle();
    await tester.tap(
        find.text(TrainStrings.orderSameHand(TrainStrings.rightHandLabel)));
    await tester.pumpAndSettle();
    expect(find.text(TrainStrings.targetKgWheel), findsOneWidget);
    expect(find.text(TrainStrings.targetLeftKgWheel), findsNothing);
  });

  testWidgets('%: one rep is the sheet as before', (tester) async {
    final result = await _open<List<RepetitionEntity>>(
      tester,
      const RepetitionSheet.add(
        isPercentageMode: true,
        start: NextRepStart(hand: RepetitionType.left),
      ),
    );
    expect(find.text(TrainStrings.orderAlternate), findsNothing);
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
