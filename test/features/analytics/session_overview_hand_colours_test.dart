import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/analytics/domain/entities/session_overview_entity.dart';
import 'package:forma_training/features/analytics/presentation/analytics_strings.dart';
import 'package:forma_training/features/analytics/presentation/widgets/session_overview_widget.dart';
import 'package:forma_training/features/profile/presentation/controllers/profile_controller.dart';

class _Metric extends ProfileController {
  @override
  ProfileState build() => const ProfileState(isMetricUnits: true);
}

const _hand = HandMetrics(
  totalPulls: 3,
  peakForce: null,
  rfd: null,
  sustainableForce: null,
  contactStrength100ms: null,
  contactStrength200ms: null,
  averageForce: 40,
  averageDuration: 5,
);

/// The overview speaks the charts' hand colours: left orange, right green.
void main() {
  testWidgets('the overview colours each hand as the charts do',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [profileControllerProvider.overrideWith(_Metric.new)],
      child: MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SessionOverviewWidget(
              overview: const SessionOverviewEntity(
                  leftHand: _hand, rightHand: _hand, totalPulls: 6),
              onPullTap: (_) {},
            ),
          ),
        ),
      ),
    ));

    Color? colour(String text) => tester.widget<Text>(find.text(text)).style?.color;

    expect(colour(AnalyticsStrings.leftHand.toUpperCase()),
        AppColors.chartLeftHand);
    expect(colour(AnalyticsStrings.left), AppColors.chartLeftHand);
    expect(colour(AnalyticsStrings.rightHand.toUpperCase()),
        AppColors.chartRightHand);
    expect(colour(AnalyticsStrings.right), AppColors.chartRightHand);
  });
}
