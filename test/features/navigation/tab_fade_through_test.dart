import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/navigation/presentation/widgets/tab_fade_through.dart';

/// Counts how often each tab's state is created.
final Map<String, int> _created = {};

class _Tab extends StatefulWidget {
  final String name;
  const _Tab(this.name);

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  @override
  void initState() {
    super.initState();
    _created.update(widget.name, (n) => n + 1, ifAbsent: () => 1);
  }

  @override
  Widget build(BuildContext context) => Text(widget.name);
}

Widget _app(String tab, {bool disableAnimations = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: TabFadeThrough(tabKey: tab, child: _Tab(tab)),
      ),
    );

void main() {
  setUp(_created.clear);

  testWidgets('the old tab keeps its state while it fades out', (tester) async {
    await tester.pumpWidget(_app('home'));
    await tester.pumpWidget(_app('train'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('home'), findsOneWidget);
    expect(find.text('train'), findsOneWidget);
    expect(_created['home'], 1);

    await tester.pumpAndSettle();
    expect(find.text('home'), findsNothing);
    expect(find.text('train'), findsOneWidget);
  });

  testWidgets('the old tab takes no taps while it fades out', (tester) async {
    await tester.pumpWidget(_app('home'));
    await tester.pumpWidget(_app('train'));
    await tester.pump(const Duration(milliseconds: 10));

    expect(find.text('home').hitTestable(), findsNothing);
  });

  testWidgets('going back to a tab that is still fading out', (tester) async {
    await tester.pumpWidget(_app('home'));
    await tester.pumpWidget(_app('train'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(_app('home'));
    await tester.pump(const Duration(milliseconds: 10));

    // The Home that is leaving takes no taps; only the new one does
    expect(find.text('home'), findsNWidgets(2));
    expect(find.text('home').hitTestable(), findsOneWidget);
    expect(find.text('train').hitTestable(), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(find.text('train'), findsNothing);
  });

  testWidgets('reduce motion switches at once', (tester) async {
    await tester.pumpWidget(_app('home', disableAnimations: true));
    await tester.pumpWidget(_app('train', disableAnimations: true));
    await tester.pump();

    expect(find.text('home'), findsNothing);
    expect(find.text('train'), findsOneWidget);
  });
}
