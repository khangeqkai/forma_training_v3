import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_strings.dart';
import '../../../device/presentation/widgets/device_connection_widget.dart';

class DeviceSettingsPage extends ConsumerWidget {
  const DeviceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.deviceSettings),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: const DeviceConnectionWidget(),
    );
  }
}