import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/core/widgets/header_icon_button.dart';

void main() {
  Future<void> pump(WidgetTester tester, VoidCallback? onPressed) =>
      tester.pumpWidget(MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(
          body: Center(
            child: HeaderIconButton(
              icon: Icons.add,
              label: 'New workout',
              onPressed: onPressed,
            ),
          ),
        ),
      ));

  testWidgets('is as tall as the connection pill beside it', (tester) async {
    await pump(tester, () {});
    expect(tester.getSize(find.byType(HeaderIconButton)),
        const Size.square(AppComponentHeights.buttonMedium));
  });

  testWidgets('a tap runs its action; screen readers hear its label',
      (tester) async {
    var taps = 0;
    await pump(tester, () => taps++);
    await tester.tap(find.byType(HeaderIconButton));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(HeaderIconButton)),
      matchesSemantics(
        label: 'New workout',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
  });

  testWidgets('without an action it is disabled and dimmed', (tester) async {
    await pump(tester, null);
    await tester.tap(find.byType(HeaderIconButton));
    final icon = tester.widget<Icon>(find.byIcon(Icons.add));
    expect(icon.color!.a, lessThan(1));
    expect(
      tester.getSemantics(find.byType(HeaderIconButton)),
      matchesSemantics(
        label: 'New workout',
        isButton: true,
        hasEnabledState: true,
      ),
    );
  });
}
