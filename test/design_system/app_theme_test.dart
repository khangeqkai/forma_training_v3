import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';

void main() {
  final theme = AppTheme.build();

  test('every text role sits on the 4px grid and carries its weight', () {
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
      expect(line.round() % 4, 0, reason: '$role line is ${line}px');
      expect(style.fontFamily, AppTextTheme.fontFamily, reason: role);
      expect(style.fontWeight, isNotNull, reason: role);
    }
  });

  test('headings are bold, titles semibold, body regular', () {
    final text = theme.textTheme;
    for (final style in [
      text.displayLarge,
      text.headlineMedium,
      text.headlineSmall,
      text.titleLarge,
    ]) {
      expect(style!.fontWeight, FontWeight.w700);
    }
    expect(text.titleMedium!.fontWeight, FontWeight.w600);
    expect(text.bodyMedium!.fontWeight, FontWeight.w400);
    // Sentences get room between lines.
    expect(text.bodyMedium!.fontSize! * text.bodyMedium!.height!, 20);
  });

  test('every button is as tall as the bottom bar buttons', () {
    for (final style in [
      theme.filledButtonTheme.style!,
      theme.outlinedButtonTheme.style!,
      theme.textButtonTheme.style!,
    ]) {
      expect(style.minimumSize!.resolve({})!.height,
          AppComponentHeights.buttonMedium);
    }
  });

  test('one red: errors and failures share it, and it reads as text', () {
    expect(theme.colorScheme.error, AppColors.danger);
    // White would be under 3:1 on the red fill: text on it is black.
    expect(theme.colorScheme.onError, const Color(0xFF000000));
  });

  test('the base surface is dark, not the grey of controls', () {
    expect(theme.colorScheme.surface, isNot(AppColors.control));
    expect(theme.colorScheme.surface.computeLuminance(), lessThan(0.05));
  });

  test('button and chip labels are Montserrat', () {
    // These themes take styles straight from the type scale, which the
    // theme's own font does not reach.
    final styles = {
      'filled': theme.filledButtonTheme.style!.textStyle!.resolve({}),
      'outlined': theme.outlinedButtonTheme.style!.textStyle!.resolve({}),
      'text': theme.textButtonTheme.style!.textStyle!.resolve({}),
      'chip': theme.chipTheme.labelStyle,
    };
    for (final MapEntry(key: name, value: style) in styles.entries) {
      expect(style!.fontFamily, AppTextTheme.fontFamily, reason: name);
    }
  });

  group('chips', () {
    final chips = theme.chipTheme;
    final scheme = theme.colorScheme;
    const selected = {WidgetState.selected};
    const unselected = <WidgetState>{};

    test('a selected chip is gold, an unselected one white', () {
      expect((chips.side! as WidgetStateBorderSide).resolve(selected)?.color,
          scheme.tertiary);
      expect(chips.labelStyle!.color, isA<WidgetStateColor>());
      final label = chips.labelStyle!.color! as WidgetStateColor;
      expect(label.resolve(selected), scheme.tertiary);
      expect(label.resolve(unselected), scheme.primary);
    });

    test('fills are opaque: a chip paints over the grey canvas colour', () {
      expect(chips.color!.resolve(selected)!.a, 1);
      expect(chips.color!.resolve(unselected)!.a, 1);
    });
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

  testWidgets('chip and button labels scale with the text', (tester) async {
    tester.view.physicalSize = const Size(340, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late ThemeData scaled;
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      builder: (context, child) => ResponsiveTextTheme(child: child!),
      home: Builder(builder: (context) {
        scaled = Theme.of(context);
        return const SizedBox();
      }),
    ));
    const factor = 0.95;
    expect(scaled.chipTheme.labelStyle!.fontSize, closeTo(14 * factor, 0.001));
    expect(scaled.chipTheme.labelStyle!.color, isA<WidgetStateColor>(),
        reason: 'scaling keeps the selected colour');
    for (final style in [
      scaled.filledButtonTheme.style!,
      scaled.outlinedButtonTheme.style!,
      scaled.textButtonTheme.style!,
    ]) {
      expect(style.textStyle!.resolve({})!.fontSize,
          closeTo(14 * factor, 0.001));
    }
  });
}
