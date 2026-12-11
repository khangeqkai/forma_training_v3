import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../widgets/device_pairing_dialog.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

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
    showGlassDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) => const DevicePairingDialog(),
    );
  }
}
