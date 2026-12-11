import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/durations.dart';
import 'package:forma_training/core/widgets/glass_dialog_route.dart';

const _dialogKey = Key('dialog');

/// Opens a dialog from a button, with reduce motion set as given.
Future<void> _openDialog(WidgetTester tester,
    {bool reduceMotion = false}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => showGlassDialog<void>(
              context: context,
              builder: (_) => const SizedBox(key: _dialogKey),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pump();
}

double _opacity(WidgetTester tester) =>
    PopUpFade.of(tester.element(find.byKey(_dialogKey)));

double _scale(WidgetTester tester) => tester
    .widget<Transform>(
      find
          .ancestor(
              of: find.byKey(_dialogKey), matching: find.byType(Transform))
          .first,
    )
    .transform
    .entry(0, 0);

void main() {
  testWidgets('opens by fading in and growing to full size', (tester) async {
    await _openDialog(tester);
    expect(_opacity(tester), 0);
    expect(_scale(tester), closeTo(0.92, 0.001));

    await tester.pump(AppDurations.medium ~/ 2);
    expect(_opacity(tester), inExclusiveRange(0, 1));
    expect(_scale(tester), inExclusiveRange(0.92, 1));

    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
    expect(_scale(tester), 1);
  });

  testWidgets('closes by fading out at full size', (tester) async {
    await _openDialog(tester);
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.byKey(_dialogKey))).pop();
    await tester.pump();
    await tester.pump(AppDurations.fast ~/ 2);
    expect(_opacity(tester), inExclusiveRange(0, 1));
    expect(_scale(tester), 1);

    await tester.pump(AppDurations.fast);
    expect(find.byKey(_dialogKey), findsNothing);
  });

  testWidgets('opens instantly with reduce motion on', (tester) async {
    await _openDialog(tester, reduceMotion: true);
    await tester.pump();
    expect(_opacity(tester), 1);
    expect(_scale(tester), 1);
  });
}
