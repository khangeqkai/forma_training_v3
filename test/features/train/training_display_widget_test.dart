import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/profile/presentation/controllers/profile_controller.dart';
import 'package:forma_training/features/train/domain/entities/training_display_state_entity.dart';
import 'package:forma_training/features/train/presentation/widgets/training_display_widget.dart';

class _MetricProfile extends ProfileController {
  @override
  ProfileState build() => const ProfileState(isMetricUnits: true);
}

/// The readout sits directly in its caller's Stack. If its Positioned is
/// wrapped in anything, a release build shows Flutter's grey error box over
/// the whole screen; a test sees the misuse as an exception.
void main() {
  for (final (mode, state) in [
    ('structured_training', TrainingDisplayState.activeReading),
    ('playground', null),
    ('max_pull', null),
  ]) {
    testWidgets('$mode readout is placed directly in the Stack',
        (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          profileControllerProvider.overrideWith(_MetricProfile.new),
        ],
        child: MaterialApp(
          theme: AppTheme.build(),
          home: Scaffold(
            body: Stack(
              children: [
                TrainingDisplayWidget(
                  trainingMode: mode,
                  currentValue: 12.3,
                  hasReachedThreshold: true,
                  forceState: state,
                ),
              ],
            ),
          ),
        ),
      ));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(Positioned), findsOneWidget);
    });
  }
}
