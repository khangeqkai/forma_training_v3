import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/core/widgets/glass_card.dart';
import 'package:forma_training/core/widgets/insight_placeholder.dart';
import 'package:forma_training/core/widgets/insight_widgets.dart';
import 'package:forma_training/core/widgets/motion/arrival.dart';
import 'package:forma_training/core/widgets/motion/count_up.dart';
import 'package:forma_training/core/widgets/motion/press_scale.dart';

/// A page on a route of its own, so it gets its own arrival run.
Widget _page(Widget child, {bool reduceMotion = false}) => MaterialApp(
      theme: AppTheme.build(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(body: child),
      ),
    );

double _opacityOf(WidgetTester tester, Finder child) {
  final opacity = tester.widget<Opacity>(
      find.ancestor(of: child, matching: find.byType(Opacity)).first);
  return opacity.opacity;
}

void main() {
  group('CountUpFormat', () {
    test('keeps decimals, groups and leading zeros', () {
      expect(CountUpFormat.at('46.5', 0.5), '23.3');
      expect(CountUpFormat.at('1,204', 0.5), '602');
      expect(CountUpFormat.at('12,000', 0.5), '6,000');
      expect(CountUpFormat.at('1:05', 1), '1:05');
      expect(CountUpFormat.at('1:05', 0), '0:00');
      expect(CountUpFormat.at('2 14', 0.5), '1 7');
      expect(CountUpFormat.at('14/15', 0), '0/0');
    });

    test('leaves text without numbers alone', () {
      expect(CountUpFormat.hasNumber('–'), isFalse);
      expect(CountUpFormat.at('–', 0.5), '–');
    });
  });

  group('A page coming alive', () {
    testWidgets('a number counts up to its value', (tester) async {
      await tester.pumpWidget(_page(const InsightValue(value: '46.5')));
      expect(find.text('0.0', findRichText: true), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('46.5', findRichText: true), findsOneWidget);
    });

    testWidgets('a new value shows at once', (tester) async {
      await tester.pumpWidget(_page(const InsightValue(value: '46.5')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_page(const InsightValue(value: '47.0')));
      expect(find.text('47.0', findRichText: true), findsOneWidget);
    });

    testWidgets('cards arrive one after another', (tester) async {
      await tester.pumpWidget(_page(const Column(children: [
        GlassCard(child: Text('first')),
        GlassCard(child: Text('second')),
      ])));
      expect(_opacityOf(tester, find.text('first')), 0);
      // The first card's timer fires, its fade starts on the next frame; the
      // second waits its turn
      await tester.pump(AppDurations.stagger ~/ 3);
      await tester.pump(AppDurations.stagger ~/ 3);
      expect(_opacityOf(tester, find.text('first')), greaterThan(0));
      expect(_opacityOf(tester, find.text('second')), 0);
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, find.text('second')), 1);
    });

    testWidgets('a card inside a card comes with it', (tester) async {
      await tester.pumpWidget(_page(const GlassCard(
        child: GlassCard(child: Text('inner')),
      )));
      final fades = tester
          .widgetList<Opacity>(find.ancestor(
              of: find.text('inner'), matching: find.byType(Opacity)))
          .map((opacity) => opacity.opacity)
          .toList();
      // Its own fill is already full; the outer card's fade carries it
      expect(fades, [1, 0]);
      await tester.pumpAndSettle();
    });

    testWidgets('nothing moves with reduce motion', (tester) async {
      await tester.pumpWidget(_page(
        const Column(children: [
          GlassCard(child: Text('card')),
          InsightValue(value: '46.5'),
        ]),
        reduceMotion: true,
      ));
      expect(_opacityOf(tester, find.text('card')), 1);
      expect(find.text('46.5', findRichText: true), findsOneWidget);
    });

    testWidgets('after the live moment, new cards show at once',
        (tester) async {
      await tester.pumpWidget(_page(const GlassCard(child: Text('first'))));
      await tester.pumpAndSettle();
      await tester.runAsync(
          () => Future.delayed(ArrivalRun.liveFor + AppDurations.medium));
      await tester.pumpWidget(_page(const Column(children: [
        GlassCard(child: Text('first')),
        InsightValue(value: '46.5'),
      ])));
      expect(find.text('46.5', findRichText: true), findsOneWidget);
    });

    testWidgets('a tab comes alive only the first time it shows',
        (tester) async {
      Widget tab() => _page(const ArrivalScope(
            id: 'test-tab',
            child: InsightValue(value: '46.5'),
          ));
      await tester.pumpWidget(tab());
      expect(find.text('0.0', findRichText: true), findsOneWidget);
      await tester.pumpAndSettle();
      await tester.runAsync(
          () => Future.delayed(ArrivalRun.liveFor + AppDurations.medium));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(tab());
      expect(find.text('46.5', findRichText: true), findsOneWidget);
    });
  });

  group('Press', () {
    testWidgets('a tappable card sinks while pressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_page(Center(
        child: GlassCard(onTap: () => taps++, child: const Text('card')),
      )));
      await tester.pumpAndSettle();
      final gesture =
          await tester.startGesture(tester.getCenter(find.text('card')));
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<AnimatedScale>(find.byType(AnimatedScale))
              .scale,
          PressScale.pressedScale);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
          1);
      expect(taps, 1);
    });
  });

  group('Loading', () {
    testWidgets('a placeholder keeps the height of its content',
        (tester) async {
      await tester.pumpWidget(_page(const Align(
        alignment: Alignment.topLeft,
        child: InsightPlaceholder.handBoxes(),
      )));
      final placeholder =
          tester.getSize(find.byType(InsightPlaceholder)).height;
      List<Widget> box(BuildContext context) => [
            const InsightValue(value: '46.5', unit: 'kg'),
            Text('max', style: InsightText.label(context)),
          ];
      await tester.pumpWidget(_page(Align(
        alignment: Alignment.topLeft,
        child: Builder(
          builder: (context) =>
              InsightHandBoxes(left: box(context), right: box(context)),
        ),
      )));
      await tester.pumpAndSettle();
      final content = tester.getSize(find.byType(InsightHandBoxes)).height;
      expect(placeholder, closeTo(content, 1));
    });
  });
}
