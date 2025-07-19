import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/logger_service.dart';
import '../widgets/device_pairing_dialog.dart';

part 'home_controller.g.dart';

@riverpod
class HomeController extends _$HomeController {
  @override
  void build() {
    // No initial state needed for home controller
    return;
  }

  /// Shows the device pairing dialog
  void showDevicePairingDialog(BuildContext context) {
    LoggerService.logUserAction(
      action: 'device_pairing_dialog_requested',
      feature: 'home',
      context: {
        'trigger': 'pair_device_button',
        'user_intent': 'device_connection',
      },
    );

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) => const DevicePairingDialog(),
    );
  }
}