import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/constants/app_strings.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/core/widgets/header_icon_button.dart';
import 'package:forma_training/core/widgets/keyboard_visibility_scope.dart';
import 'package:forma_training/features/home/presentation/widgets/device_pairing_dialog.dart';
import 'package:forma_training/features/train/presentation/train_strings.dart';
import 'package:forma_training/features/navigation/presentation/pages/main_navigation_page.dart';
import 'package:forma_training/features/train/domain/entities/training_template_entity.dart';
import 'package:forma_training/features/train/presentation/training_session_strings.dart';

import 'train_tab_fakes.dart';

void main() {
  Future<void> pumpTrainTab(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: trainTabOverrides(),
      child: MaterialApp(
        theme: AppTheme.build(),
        builder: (context, child) => KeyboardVisibilityScope(child: child!),
        home: const MainNavigationPage(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the Train tab lists the workouts under its own header',
      (tester) async {
    await pumpTrainTab(tester);

    expect(find.text(AppStrings.train), findsWidgets);
    expect(
      find.widgetWithIcon(HeaderIconButton, Icons.add),
      findsOneWidget,
      reason: 'a new workout is made from the header',
    );
    expect(find.bySemanticsLabel(TrainingSessionStrings.newWorkout),
        findsOneWidget);
    expect(find.widgetWithText(ActionChip, AppStrings.playground),
        findsOneWidget);
    expect(find.widgetWithText(ActionChip, TrainStrings.maxPullChip),
        findsOneWidget);
    for (final template in TrainingTemplateEntity.getAllTemplates()) {
      expect(find.text(template.name), findsOneWidget, reason: template.name);
    }
  });

  testWidgets('the Max pull chip asks to pair when no device is connected',
      (tester) async {
    await pumpTrainTab(tester);
    await tester.tap(find.widgetWithText(ActionChip, TrainStrings.maxPullChip));
    await tester.pumpAndSettle();
    expect(find.byType(DevicePairingDialog), findsOneWidget);
  });
}
