import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/colors.dart';
import 'package:forma_training/features/train/domain/services/hold_zone_tracker.dart';
import 'package:forma_training/features/train/presentation/providers/hold_zone_provider.dart';
import 'package:forma_training/features/train/presentation/utils/training_session_utils.dart';

class _Zone extends HoldZoneNotifier {
  _Zone(this.zone);

  final HoldZone zone;

  @override
  HoldZone build() => zone;
}

void main() {
  Future<BoxDecoration?> background(WidgetTester tester, String trainingType,
      {HoldZone zone = HoldZone.none}) async {
    late BoxDecoration? decoration;
    await tester.pumpWidget(ProviderScope(
      key: ValueKey((trainingType, zone)),
      overrides: [holdZoneNotifierProvider.overrideWith(() => _Zone(zone))],
      child: Consumer(builder: (context, ref, _) {
        decoration = TrainingSessionUtils.getBackgroundDecoration(
            context, trainingType,
            ref: ref);
        return const SizedBox();
      }),
    ));
    return decoration;
  }

  Color bottom(BoxDecoration? decoration) =>
      (decoration!.gradient! as LinearGradient).colors.last;

  testWidgets('Playground and max pull keep the normal background',
      (tester) async {
    for (final type in ['playground', 'max_pull']) {
      expect((await background(tester, type))!.gradient,
          AppColors.backgroundGradient,
          reason: type);
    }
  });

  testWidgets('a structured hold ends on the dark tint of its zone',
      (tester) async {
    final expected = {
      HoldZone.none: AppColors.backgroundBottom,
      HoldZone.inZone: AppColors.zoneOnTarget,
      HoldZone.under: AppColors.zoneUnder,
      HoldZone.over: AppColors.zoneOver,
    };
    for (final MapEntry(key: zone, value: colour) in expected.entries) {
      expect(bottom(await background(tester, 'structured_training', zone: zone)),
          colour,
          reason: zone.name);
    }
  });
}
