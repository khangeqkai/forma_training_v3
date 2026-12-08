import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/bottom_bar_geometry.dart';
import 'package:forma_training/core/theme/responsive_helpers.dart';
import 'package:forma_training/core/widgets/circular_icon_button.dart';
import 'package:forma_training/core/widgets/keyboard_visibility_scope.dart';
import 'package:forma_training/core/widgets/unified_bottom_bar.dart';
import 'package:forma_training/features/navigation/domain/entities/navigation_state.dart';
import 'package:forma_training/features/navigation/presentation/widgets/custom_bottom_navigation.dart';

/// The chart baseline on training pages is computed from [BottomBarGeometry]
/// rather than measured. These tests pin the bars to that geometry, so a bar
/// that moves without the geometry (and so without the baseline) fails here.
void main() {
  const bottomInset = 34.0;

  for (final width in [390.0, 340.0]) {
    group('${width.toInt()}px wide screen', () {
      testWidgets('UnifiedBottomBar buttons sit where the geometry says',
          (tester) async {
        late BottomBarGeometry geometry;
        await _pump(tester, width, bottomInset, (context) {
          geometry = BottomBarGeometry.of(context);
          return UnifiedBottomBar.backAndAdd(onBack: () {}, onAdd: () {});
        });

        final screenHeight = tester.view.physicalSize.height;
        for (final button in tester
            .widgetList<CircularIconButton>(find.byType(CircularIconButton))) {
          final rect = tester.getRect(find.byWidget(button));
          expect(rect.height, geometry.buttonSize);
          expect(
            screenHeight - bottomInset - rect.center.dy,
            geometry.buttonCenterAboveSafeArea,
          );
        }
        expect(
          tester
              .getRect(find.ancestor(
                of: find.byIcon(Icons.arrow_back),
                matching: find.byType(CircularIconButton),
              ))
              .left,
          geometry.sideInset,
        );
      });

      testWidgets('main navigation bar lines up with UnifiedBottomBar',
          (tester) async {
        await _pump(tester, width, bottomInset, (context) {
          return UnifiedBottomBar.backOnly(onPressed: () {});
        });
        final barButton = tester.getRect(find.byType(CircularIconButton));

        await _pump(tester, width, bottomInset, (context) {
          return Positioned(
            left: 0,
            right: 0,
            bottom: BottomBarGeometry.bottomOffset(context),
            child: CustomBottomNavigation(
              currentTab: AppTab.home,
              onTabSelected: (_) {},
            ),
          );
        });
        final navButton = tester.getRect(find.ancestor(
          of: find.byIcon(Icons.home),
          matching: find.byType(CircularIconButton),
        ));

        expect(navButton, barButton);
      });
    });
  }

  testWidgets('scaled spacing stays on the 4px grid', (tester) async {
    late BuildContext context;
    await _pump(tester, 340, 0, (ctx) {
      context = ctx;
      return const SizedBox.shrink();
    });
    expect(ResponsiveUtils.isSmallMobile(context), isTrue);
    for (final base in [4.0, 8.0, 16.0, 24.0, 32.0, 48.0]) {
      final scaled = ResponsiveUtils.responsiveSpacing(context, base);
      expect(scaled % 4, 0, reason: '$base scaled to $scaled');
      expect(scaled, greaterThan(0));
    }
    expect(ResponsiveUtils.responsiveSpacing(context, 16), 12);
    // Off-grid inputs are scaled exactly; the token guard flags them.
    expect(ResponsiveUtils.responsiveSpacing(context, 10), 8.5);
  });
}

Future<void> _pump(
  WidgetTester tester,
  double width,
  double bottomInset,
  Widget Function(BuildContext context) buildBar,
) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(bottom: bottomInset);
  tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: KeyboardVisibilityScope(
        child: Scaffold(
          body: Builder(
            builder: (context) => Stack(children: [buildBar(context)]),
          ),
        ),
      ),
    ),
  );
}
