import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/entities/session_rating_entity.dart';
import 'package:forma_training/features/train/presentation/services/max_pull_save_modal_handler.dart';

void main() {
  testWidgets('opening and dismissing the rating picker stores no rating',
      (tester) async {
    final handler = MaxPullSaveModalHandler();
    final chosen = <SessionRating>[];
    late BuildContext pageContext;

    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) {
        pageContext = context;
        return const Scaffold();
      }),
    ));

    final shown = handler.showSessionRatingPicker(
      context: pageContext,
      notesFocusNode: FocusNode(),
      currentRating: null,
      onRatingChanged: chosen.add,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(handler.isModalOpen, isTrue);

    // Dismiss by tapping the barrier
    await tester.tapAt(const Offset(1, 1));
    await tester.pumpAndSettle();
    await shown;

    expect(chosen, isEmpty);
  });

  testWidgets('Continue without scrolling chooses the highlighted rating',
      (tester) async {
    final handler = MaxPullSaveModalHandler();
    final chosen = <SessionRating>[];
    late BuildContext pageContext;

    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) {
        pageContext = context;
        return const Scaffold();
      }),
    ));

    final shown = handler.showSessionRatingPicker(
      context: pageContext,
      notesFocusNode: FocusNode(),
      currentRating: null,
      onRatingChanged: chosen.add,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    await shown;

    expect(chosen, [const SessionRating.moderate()]);
    expect(handler.isModalOpen, isFalse);
  });
}
