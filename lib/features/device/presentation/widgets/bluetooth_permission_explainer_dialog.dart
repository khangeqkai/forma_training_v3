import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/glassmorphic_dialog_widget.dart';
import '../../../../core/widgets/dialog_icon_badge.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// Native (Android/iOS) only: tells the user why the OS is about to ask for
/// Bluetooth access, before the first OS prompt. Never shown in a browser,
/// where the browser's own device picker is the permission prompt.
class BluetoothPermissionExplainerDialog extends StatelessWidget {
  const BluetoothPermissionExplainerDialog({super.key});

  /// Resolves true when the user continues, false for "Not now" or dismissal.
  static Future<bool> show(BuildContext context) async {
    final accepted = await showGlassDialog<bool>(
      context: context,
      builder: (_) => const BluetoothPermissionExplainerDialog(),
    );
    return accepted ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return GlassmorphicDialogWidget(
      icon: const DialogIconBadge(Icons.bluetooth_searching),
      title: AppStrings.permissionExplainerTitle,
      message: Platform.isIOS
          ? AppStrings.permissionExplainerBodyIos
          : AppStrings.permissionExplainerBodyAndroid,
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.continueLabel),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.notNow),
          ),
        ),
      ],
    );
  }
}
