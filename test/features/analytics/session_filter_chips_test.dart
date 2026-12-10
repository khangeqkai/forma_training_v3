import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/analytics/domain/entities/session_filter_entity.dart';
import 'package:forma_training/features/analytics/presentation/analytics_strings.dart';
import 'package:forma_training/features/analytics/presentation/controllers/paginated_sessions_controller.dart';
import 'package:forma_training/features/analytics/presentation/controllers/session_filter_controller.dart';
import 'package:forma_training/features/analytics/presentation/widgets/session_filter_chips.dart';

class _Filter extends SessionFilterController {
  _Filter(this.initial);

  final SessionFilterEntity initial;

  @override
  SessionFilterEntity build() => initial;
}

class _Sessions extends PaginatedSessionsController {
  int loads = 0;

  @override
  PaginatedSessionsState build() => const PaginatedSessionsState();

  @override
  Future<void> loadInitialSessions() async => loads++;
}

void main() {
  late _Sessions sessions;

  Future<ProviderContainer> pumpChips(
      WidgetTester tester, SessionFilterEntity filter) async {
    sessions = _Sessions();
    final container = ProviderContainer(overrides: [
      sessionFilterControllerProvider.overrideWith(() => _Filter(filter)),
      paginatedSessionsControllerProvider.overrideWith(() => sessions),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.build(),
        home: const Scaffold(body: SessionFilterChips()),
      ),
    ));
    return container;
  }

  final year = DateTime.now().year;
  final november = SessionFilterEntity(
    startDate: DateTime(year, 11, 1),
    endDate: DateTime(year, 11, 30),
    sessionRating: 'hard',
    deviceId: 'device-1',
    deviceName: 'Forma',
  );

  testWidgets('every filter from the dialog shows as its own chip',
      (tester) async {
    await pumpChips(tester, november);

    expect(find.text('Nov 1 – Nov 30'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Forma'), findsOneWidget);
    expect(find.byType(InputChip), findsNWidgets(3));
    for (final type in SessionType.values) {
      expect(find.text(type.displayName), findsOneWidget);
    }
  });

  testWidgets('no dialog filter, no removable chip', (tester) async {
    await pumpChips(tester, const SessionFilterEntity());
    expect(find.byType(InputChip), findsNothing);
    expect(find.byType(FilterChip), findsNWidgets(SessionType.values.length));
  });

  testWidgets('removing a chip clears that filter and reloads max pulls',
      (tester) async {
    final container = await pumpChips(tester, november);

    await tester.tap(find.descendant(
      of: find.widgetWithText(InputChip, 'Hard'),
      matching: find.byIcon(Icons.clear),
    ));
    await tester.pump();

    final filter = container.read(sessionFilterControllerProvider);
    expect(filter.sessionRating, isNull);
    expect(filter.startDate, isNotNull, reason: 'other filters stay');
    expect(sessions.loads, 1);
    expect(find.text('Hard'), findsNothing);
  });

  testWidgets('a session type chip selects that type', (tester) async {
    final container = await pumpChips(tester, const SessionFilterEntity());
    await tester.tap(find.text(SessionType.maxPull.displayName));
    await tester.pump();
    expect(container.read(sessionFilterControllerProvider).sessionType,
        SessionType.maxPull);
  });

  group('date range chip label', () {
    test('this year leaves the year out', () {
      expect(
          AnalyticsStrings.dateRangeChip(
              DateTime(2026, 11, 1), DateTime(2026, 11, 30),
              currentYear: 2026),
          'Nov 1 – Nov 30');
    });

    test('another year shows it', () {
      expect(
          AnalyticsStrings.dateRangeChip(
              DateTime(2024, 11, 1), DateTime(2024, 11, 30),
              currentYear: 2026),
          'Nov 1, 2024 – Nov 30, 2024');
    });

    test('an open range says from or until', () {
      expect(
          AnalyticsStrings.dateRangeChip(DateTime(2026, 3, 5), null,
              currentYear: 2026),
          'From Mar 5');
      expect(
          AnalyticsStrings.dateRangeChip(null, DateTime(2026, 3, 5),
              currentYear: 2026),
          'Until Mar 5');
    });

    test('no dates is an error, not an empty chip', () {
      expect(() => AnalyticsStrings.dateRangeChip(null, null, currentYear: 2026),
          throwsArgumentError);
    });
  });
}
