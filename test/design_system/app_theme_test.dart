import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';

void main() {
  final theme = AppTheme.build();

  test('every text role sits on the 8px grid', () {
    final styles = {
      'displayLarge': theme.textTheme.displayLarge,
      'displayMedium': theme.textTheme.displayMedium,
      'displaySmall': theme.textTheme.displaySmall,
      'headlineLarge': theme.textTheme.headlineLarge,
      'headlineMedium': theme.textTheme.headlineMedium,
      'headlineSmall': theme.textTheme.headlineSmall,
      'titleLarge': theme.textTheme.titleLarge,
      'titleMedium': theme.textTheme.titleMedium,
      'titleSmall': theme.textTheme.titleSmall,
      'bodyLarge': theme.textTheme.bodyLarge,
      'bodyMedium': theme.textTheme.bodyMedium,
      'bodySmall': theme.textTheme.bodySmall,
      'labelLarge': theme.textTheme.labelLarge,
      'labelMedium': theme.textTheme.labelMedium,
      'labelSmall': theme.textTheme.labelSmall,
    };
    for (final MapEntry(key: role, value: style) in styles.entries) {
      final line = style!.fontSize! * style.height!;
      expect(line.round() % 8, 0, reason: '$role line is ${line}px');
      expect(style.fontFamily, AppTextTheme.fontFamily, reason: role);
    }
  });

  Future<TextStyle> bodyStyleAt(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late TextStyle style;
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      builder: (context, child) => ResponsiveTextTheme(child: child!),
      home: Builder(builder: (context) {
        style = Theme.of(context).textTheme.bodyMedium!;
        return const SizedBox();
      }),
    ));
    return style;
  }

  testWidgets('text keeps its size on a standard phone', (tester) async {
    expect((await bodyStyleAt(tester, 390)).fontSize, 14);
  });

  testWidgets('text scales down on a narrow phone', (tester) async {
    final style = await bodyStyleAt(tester, 340);
    expect(style.fontSize, closeTo(14 * 0.95, 0.001));
  });
}
