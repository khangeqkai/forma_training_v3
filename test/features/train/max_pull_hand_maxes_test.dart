import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/profile/presentation/controllers/profile_controller.dart';
import 'package:forma_training/features/train/domain/services/max_pull_statistics_service.dart';
import 'package:forma_training/features/train/presentation/providers/max_pull_data_provider.dart';
import 'package:forma_training/features/train/presentation/train_strings.dart';
import 'package:forma_training/features/train/presentation/widgets/max_pull_hand_maxes.dart';

class _Metric extends ProfileController {
  @override
  ProfileState build() => const ProfileState(isMetricUnits: true);
}

Future<void> _pump(
  WidgetTester tester, {
  required String? deviceId,
  Future<MaxPullStatistics> Function()? records,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileControllerProvider.overrideWith(_Metric.new),
        if (deviceId != null && records != null)
          maxPullStatisticsByDeviceProvider(deviceId)
              .overrideWith((ref) => records()),
      ],
      child: MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(
          body: MaxPullHandMaxes(
            leftKg: 41.5,
            rightKg: 38.0,
            deviceId: deviceId,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a hand that beats its record on the edge is tagged',
      (tester) async {
    await _pump(
      tester,
      deviceId: 'edge-20',
      records: () async => const MaxPullStatistics(
        allTimeMax: 40.0,
        leftHandMax: 39.0,
        rightHandMax: 40.0,
      ),
    );
    expect(find.text('41.5 kg'), findsOneWidget);
    expect(find.text(TrainStrings.newBest), findsOneWidget);
  });

  testWidgets('no edge picked: maxes only, no tag', (tester) async {
    await _pump(tester, deviceId: null);
    expect(find.text('41.5 kg'), findsOneWidget);
    expect(find.text(TrainStrings.newBest), findsNothing);
  });

  testWidgets('first test on the edge: no tag, no error', (tester) async {
    await _pump(
      tester,
      deviceId: 'edge-20',
      records: () async =>
          throw const NetworkFailure('none yet', noMaxPullDataCode),
    );
    expect(find.text(TrainStrings.newBest), findsNothing);
    expect(find.text(TrainStrings.recordCheckFailed), findsNothing);
  });

  testWidgets('a record that cannot be read is said, not hidden',
      (tester) async {
    await _pump(
      tester,
      deviceId: 'edge-20',
      records: () async =>
          throw const NetworkFailure('offline', 'network_error'),
    );
    expect(find.text(TrainStrings.newBest), findsNothing);
    expect(find.text(TrainStrings.recordCheckFailed), findsOneWidget);
  });
}
