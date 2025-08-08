import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/session_rating_entity.dart';
import '../widgets/modals/session_rating_modal.dart';
import '../widgets/modals/device_picker_modal.dart';

class MaxPullSaveModalHandler {
  bool _isModalOpen = false;
  
  bool get isModalOpen => _isModalOpen;
  
  Future<void> showSessionRatingPicker({
    required BuildContext context,
    required FocusNode notesFocusNode,
    required SessionRating? currentRating,
    required Function(SessionRating) onRatingChanged,
  }) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    notesFocusNode.unfocus();
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 200));

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    // Set default if no value exists
    final initialRating = currentRating ?? const SessionRating.feltGreat();
    
    // Call the callback to set the default
    if (currentRating == null) {
      onRatingChanged(initialRating);
    }

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => SessionRatingModal(
        initialRating: initialRating,
        onRatingChanged: onRatingChanged,
      ),
    );

    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      notesFocusNode.unfocus();
    }
  }

  Future<void> showDevicePicker({
    required BuildContext context,
    required WidgetRef ref,
    required FocusNode notesFocusNode,
    required TrainingDeviceEntity? currentDevice,
    required Function(TrainingDeviceEntity?) onDeviceChanged,
  }) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    notesFocusNode.unfocus();
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 200));

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    // Ensure devices are loaded first
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _isModalOpen = false;
      return;
    }

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    // Show modal with current state (might be loading)
    showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => Consumer(
        builder: (context, ref, child) {
          final deviceState = ref.watch(trainingDeviceControllerProvider);
          
          // Trigger device loading if needed
          if (deviceState.devices.isEmpty && !deviceState.isLoading && deviceState.error == null) {
            // Schedule device loading after the modal is shown
            Future.microtask(() {
              ref.read(trainingDeviceControllerProvider.notifier).getUserDevices(user.id);
            });
          }
          
          return DevicePickerModal(
            initialDevice: currentDevice,
            devices: deviceState.devices,
            isLoading: deviceState.isLoading,
            onDeviceChanged: onDeviceChanged,
          );
        },
      ),
    ).then((_) {
      _isModalOpen = false;
      if (context.mounted) {
        FocusScope.of(context).unfocus();
        notesFocusNode.unfocus();
      }
    });
  }
}