import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/navigation/domain/entities/navigation_state.dart';
import 'package:forma_training/features/navigation/presentation/widgets/custom_bottom_navigation.dart';

/// Gold (`tertiary`) marks the active state everywhere, the nav bar included.
void main() {
  final scheme = AppTheme.build().colorScheme;

  Future<void> pump(WidgetTester tester, AppTab tab) =>
      tester.pumpWidget(MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: CustomBottomNavigation(
              currentTab: tab,
              onTabSelected: (_) {},
            ),
          ),
        ),
      ));

  testWidgets('the selected circle tab is gold, the other white',
      (tester) async {
    await pump(tester, AppTab.analytics);
    expect(tester.widget<Icon>(find.byIcon(Icons.query_stats)).color,
        scheme.tertiary);
    expect(tester.widget<Icon>(find.byIcon(Icons.home_outlined)).color,
        scheme.onSurface);
  });

  testWidgets('the selected Train pill has a gold ring', (tester) async {
    // The ring fades in: its opacity says whether it shows.
    double goldRing() {
      final ring = find.byWidgetPredicate((w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).border?.top.color == scheme.tertiary);
      expect(ring, findsOneWidget);
      return tester
          .widget<AnimatedOpacity>(
              find.ancestor(of: ring, matching: find.byType(AnimatedOpacity)))
          .opacity;
    }

    await pump(tester, AppTab.train);
    expect(goldRing(), 1);
    await pump(tester, AppTab.home);
    expect(goldRing(), 0);
  });
}
