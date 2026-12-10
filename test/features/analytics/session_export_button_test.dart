import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/platform/file_export.dart';
import 'package:forma_training/features/analytics/domain/entities/session_export_file.dart';
import 'package:forma_training/features/analytics/domain/entities/training_breakdown_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_session_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/services/export_cancellation.dart';
import 'package:forma_training/features/analytics/domain/usecases/build_session_export_usecase.dart';
import 'package:forma_training/features/analytics/presentation/providers/session_export_providers.dart';
import 'package:forma_training/features/analytics/presentation/widgets/session_export_button.dart';
import 'package:forma_training/features/train/domain/entities/max_pull_session_entity.dart';
import 'package:forma_training/features/train/domain/services/target_load_resolver.dart';

import 'session_export_fixtures.dart';

/// Builds finish only when the test completes them.
class _FakeUsecase implements BuildSessionExportUseCase {
  final builds = <(
    String sessionId,
    Completer<SessionExportFile>,
    ExportCancellation?,
  )>[];

  @override
  Future<SessionExportFile> maxPull(
    MaxPullSessionEntity session, {
    ExportCancellation? cancellation,
  }) {
    final completer = Completer<SessionExportFile>();
    builds.add((session.id, completer, cancellation));
    return completer.future;
  }

  @override
  Future<SessionExportFile> training(
    TrainingSessionAnalyticsEntity session,
    List<TrainingBreakdownAnalyticsEntity> reps, {
    HandMaxes? maxes,
    String? maxesUnavailableReason,
    ExportCancellation? cancellation,
  }) =>
      throw UnimplementedError();
}

/// Deliveries finish only when the test completes them.
class _FakeDeliverer {
  final calls = <(String fileName, Completer<FileExportOutcome>)>[];

  Future<FileExportOutcome> call({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    Rect? sharePositionOrigin,
  }) {
    final completer = Completer<FileExportOutcome>();
    calls.add((fileName, completer));
    return completer.future;
  }
}

SessionExportFile _fileFor(String sessionId) => SessionExportFile(
      fileName: '$sessionId.csv',
      mimeType: 'text/csv',
      bytes: Uint8List(0),
    );

void main() {
  late _FakeUsecase usecase;
  late _FakeDeliverer deliverer;
  late ValueNotifier<MaxPullSessionEntity> shown;

  final sessionA = maxPullSession();
  final sessionB = maxPullSession().copyWith(id: 'mp-2');

  Future<void> pumpButton(WidgetTester tester) async {
    usecase = _FakeUsecase();
    deliverer = _FakeDeliverer();
    shown = ValueNotifier(sessionA);
    addTearDown(shown.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        buildSessionExportUsecaseProvider.overrideWithValue(usecase),
        fileDelivererProvider.overrideWithValue(deliverer.call),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<MaxPullSessionEntity>(
            valueListenable: shown,
            builder: (_, session, __) =>
                SessionExportButton.maxPull(session: session),
          ),
        ),
      ),
    ));
  }

  Future<void> tapExport(WidgetTester tester) async {
    await tester.tap(find.byType(IconButton));
    await tester.pump();
  }

  bool isEnabled(WidgetTester tester) =>
      tester.widget<IconButton>(find.byType(IconButton)).onPressed != null;

  /// Lets snackbar timers run out so none is left pending.
  Future<void> settleSnackBars(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 10));

  testWidgets('builds on tap, shares the file, and reuses it next time',
      (tester) async {
    await pumpButton(tester);
    await tapExport(tester);
    expect(isEnabled(tester), isFalse);
    expect(usecase.builds.single.$1, 'mp-1');

    usecase.builds.single.$2.complete(_fileFor('mp-1'));
    await tester.pump();
    expect(deliverer.calls.single.$1, 'mp-1.csv');

    deliverer.calls.single.$2.complete(FileExportOutcome.shared);
    await tester.pump();
    expect(isEnabled(tester), isTrue);

    await tapExport(tester);
    expect(usecase.builds, hasLength(1), reason: 'file is kept');
    expect(deliverer.calls, hasLength(2));
    deliverer.calls.last.$2.complete(FileExportOutcome.dismissed);
    await tester.pump();
  });

  testWidgets('a session switch mid-build drops the old export silently',
      (tester) async {
    await pumpButton(tester);
    await tapExport(tester);

    shown.value = sessionB;
    await tester.pump();
    expect(isEnabled(tester), isTrue, reason: 'free for the new session');
    expect(usecase.builds.first.$3!.isCancelled, isTrue,
        reason: 'the old build stops instead of competing');

    usecase.builds.first.$2.complete(_fileFor('mp-1'));
    await tester.pump();
    expect(deliverer.calls, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
    expect(isEnabled(tester), isTrue);

    await tapExport(tester);
    expect(usecase.builds.last.$1, 'mp-2');
    usecase.builds.last.$2.complete(_fileFor('mp-2'));
    await tester.pump();
    expect(deliverer.calls.single.$1, 'mp-2.csv');
    deliverer.calls.single.$2.complete(FileExportOutcome.shared);
    await tester.pump();
  });

  testWidgets('a reload of the same session keeps the running export',
      (tester) async {
    await pumpButton(tester);
    await tapExport(tester);

    shown.value = sessionA.copyWith(notes: 'edited');
    await tester.pump();
    expect(isEnabled(tester), isFalse, reason: 'export still running');
    expect(usecase.builds.single.$3!.isCancelled, isFalse);

    usecase.builds.first.$2.complete(_fileFor('mp-1'));
    await tester.pump();
    expect(deliverer.calls.single.$1, 'mp-1.csv');
    deliverer.calls.single.$2.complete(FileExportOutcome.shared);
    await tester.pump();

    await tapExport(tester);
    expect(usecase.builds, hasLength(2), reason: 'rebuilt with the edit');
    usecase.builds.last.$2.complete(_fileFor('mp-1'));
    await tester.pump();
    deliverer.calls.last.$2.complete(FileExportOutcome.shared);
    await tester.pump();
  });

  testWidgets('a failed build is reported and retried on the next tap',
      (tester) async {
    await pumpButton(tester);
    await tapExport(tester);

    usecase.builds.single.$2
        .completeError(const FormatException('Recorded force data is damaged'));
    await tester.pump();
    expect(find.text('Export failed. Recorded force data is damaged'),
        findsOneWidget);
    expect(deliverer.calls, isEmpty);
    expect(isEnabled(tester), isTrue);

    await tapExport(tester);
    expect(usecase.builds, hasLength(2));
    usecase.builds.last.$2.complete(_fileFor('mp-1'));
    await tester.pump();
    deliverer.calls.single.$2.complete(FileExportOutcome.shared);
    await tester.pump();
    await settleSnackBars(tester);
  });

  testWidgets('a download reports where the file went', (tester) async {
    await pumpButton(tester);
    await tapExport(tester);
    usecase.builds.single.$2.complete(_fileFor('mp-1'));
    await tester.pump();
    deliverer.calls.single.$2.complete(FileExportOutcome.downloaded);
    await tester.pump();

    expect(find.text('Saved mp-1.csv to your downloads'), findsOneWidget);
    await settleSnackBars(tester);
  });

  testWidgets('no message for a session the user has left', (tester) async {
    await pumpButton(tester);
    await tapExport(tester);
    usecase.builds.single.$2.complete(_fileFor('mp-1'));
    await tester.pump();
    expect(deliverer.calls, hasLength(1));

    shown.value = sessionB;
    await tester.pump();
    deliverer.calls.single.$2.complete(FileExportOutcome.downloaded);
    await tester.pump();

    expect(find.byType(SnackBar), findsNothing);
    expect(isEnabled(tester), isTrue);
  });

  testWidgets('a platform failure gets a plain message', (tester) async {
    await pumpButton(tester);
    await tapExport(tester);
    usecase.builds.single.$2.complete(_fileFor('mp-1'));
    await tester.pump();
    deliverer.calls.single.$2
        .completeError(Exception('PlatformException(share, null)'));
    await tester.pump();

    expect(find.text('Export failed. Please try again.'), findsOneWidget);
    await settleSnackBars(tester);
  });

  testWidgets('leaving the page stops the build', (tester) async {
    await pumpButton(tester);
    await tapExport(tester);
    await tester.pumpWidget(const SizedBox());
    expect(usecase.builds.single.$3!.isCancelled, isTrue);
  });
}
