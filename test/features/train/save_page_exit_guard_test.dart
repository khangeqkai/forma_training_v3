import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/train/presentation/train_strings.dart';
import 'package:forma_training/features/train/presentation/widgets/save_page_exit_guard.dart';

/// Back on a finished session's save page asks before discarding, and never
/// leaves while a save is running.
void main() {
  late int discards;
  late bool saving;

  Future<void> openSavePage(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => SavePageExitGuard(
              isSaving: () => saving,
              onDiscardConfirmed: () async => discards++,
              child: const Scaffold(body: Text('save page')),
            ),
          )),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  setUp(() {
    discards = 0;
    saving = false;
  });

  testWidgets('back asks first and cancel keeps the page', (tester) async {
    await openSavePage(tester);
    await pressBack(tester);

    expect(find.text(TrainStrings.discard), findsOneWidget);
    await tester.tap(find.text(TrainStrings.cancel));
    await tester.pumpAndSettle();

    expect(find.text('save page'), findsOneWidget);
    expect(discards, 0);
  });

  testWidgets('confirming discard runs the discard', (tester) async {
    await openSavePage(tester);
    await pressBack(tester);
    await tester.tap(find.text(TrainStrings.discard));
    await tester.pumpAndSettle();

    expect(discards, 1);
  });

  testWidgets('back does nothing while saving', (tester) async {
    saving = true;
    await openSavePage(tester);
    await pressBack(tester);

    expect(find.text(TrainStrings.discard), findsNothing);
    expect(find.text('save page'), findsOneWidget);
  });
}
