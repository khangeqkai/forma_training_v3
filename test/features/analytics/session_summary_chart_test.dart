import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/analytics/presentation/analytics_strings.dart';
import 'package:forma_training/features/analytics/presentation/widgets/unified_session_analytics_card_widget.dart';

import 'insight_fixtures.dart';

Future<void> _pump(WidgetTester tester, Widget card) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(),
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: card,
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('one bar per work rep, each set named once, no rest bars',
      (tester) async {
    final plan = powerPlan(sets: 2, repsPerSet: 3);
    final session =
        powerSession(id: 's', completedAt: DateTime(2026, 12, 1), plan: plan);
    // Recorded rows arrive in any order; the chart sorts them itself
    final rows = powerBreakdowns('s', plan).reversed.toList();

    await _pump(
      tester,
      UnifiedSessionAnalyticsCardWidget(
        session: session,
        breakdownRecords: rows,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text(AnalyticsStrings.setName(1)), findsOneWidget);
    expect(find.text(AnalyticsStrings.setName(2)), findsOneWidget);
    // Reps numbered within their set: 1–3 twice
    expect(find.text('1'), findsNWidgets(2));
    expect(find.text('3'), findsNWidgets(2));
    expect(find.text(AnalyticsStrings.restLabel), findsNothing);
    // The top axis label would be cut off, so it is left out
    expect(find.text(AnalyticsStrings.percentLabel(150)), findsNothing);
    expect(find.text(AnalyticsStrings.percentLabel(100)), findsOneWidget);
  });

  testWidgets('a long workout scrolls instead of squeezing the bars',
      (tester) async {
    final plan = powerPlan(sets: 3, repsPerSet: 6);
    final session =
        powerSession(id: 's', completedAt: DateTime(2026, 12, 1), plan: plan);

    await _pump(
      tester,
      UnifiedSessionAnalyticsCardWidget(
        session: session,
        breakdownRecords: powerBreakdowns('s', plan),
      ),
    );

    expect(tester.takeException(), isNull);
    final scroll = find.descendant(
      of: find.byType(UnifiedSessionAnalyticsCardWidget),
      matching: find.byType(SingleChildScrollView),
    );
    expect(scroll, findsOneWidget);
    // 18 reps at one slot each are wider than the phone
    expect(tester.getSize(find.byType(BarChart)).width, greaterThan(390));
    expect(find.text(AnalyticsStrings.setName(3)), findsOneWidget);
  });
}
