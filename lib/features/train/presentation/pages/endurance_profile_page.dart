import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../controllers/endurance_profile_controller.dart';
import '../widgets/endurance_profile_selector.dart';
import '../widgets/pre_training_tare_dialog.dart';
import '../widgets/copy_profile_dialog.dart';
import 'endurance_profile_edit_page.dart';
import 'training_session_page.dart';
import '../widgets/actionable_validation_dialog.dart';
import '../../domain/services/endurance_training_validation_service.dart';

class EnduranceProfilePage extends ConsumerStatefulWidget {
  const EnduranceProfilePage({super.key});

  @override
  ConsumerState<EnduranceProfilePage> createState() =>
      _EnduranceProfilePageState();
}

class _EnduranceProfilePageState extends ConsumerState<EnduranceProfilePage> {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfiles();
    });
  }

  void _loadProfiles() async {
    final authState = ref.read(authControllerProvider);
    if (authState.user != null) {
      
      // Load training devices FIRST so profile cards can display device names
      // and profiles can be assigned to default devices
      await ref.read(trainingDeviceControllerProvider.notifier)
          .getUserDevices(authState.user!.id);
      
      // Then load profiles (which will use the loaded devices)
      ref.read(enduranceProfileControllerProvider.notifier)
          .loadProfiles(authState.user!.id);
    }
  }

  Future<void> _handleEdit() async {
    final profileState = ref.read(enduranceProfileControllerProvider);
    final currentProfile = profileState.selectedProfile;
    
    if (currentProfile == null) return;

    // Don't allow editing the default profile - create a copy instead
    if (currentProfile.isDefault) {
      final newProfileTemplate = currentProfile.copyWith(
        id: const Uuid().v4(),
        name: 'Custom ${currentProfile.name}',
        isDefault: false,
      );

      await Navigator.push<EnduranceProfileEntity>(
        context,
        MaterialPageRoute(
          builder: (context) => EnduranceProfileEditPage(
            profile: newProfileTemplate,
            isNewProfile: true,
          ),
        ),
      );
    } else {
      // Navigate to edit page for existing profile
      // The edit page will handle saving to database
      await Navigator.push<EnduranceProfileEntity>(
        context,
        MaterialPageRoute(
          builder: (context) => EnduranceProfileEditPage(
            profile: currentProfile,
            isNewProfile: false,
          ),
        ),
      );
    }
  }

  Future<void> _handleAddProfile() async {
    // Create a new profile template based on the default
    final newProfileTemplate = EnduranceProfileEntity.defaultProfile.copyWith(
      id: const Uuid().v4(),
      name: 'Custom Endurance Profile',
      isDefault: false,
    );

    // Navigate to edit page for new profile creation
    // The edit page will handle saving to database
    await Navigator.push<EnduranceProfileEntity>(
      context,
      MaterialPageRoute(
        builder: (context) => EnduranceProfileEditPage(
          profile: newProfileTemplate,
          isNewProfile: true,
        ),
      ),
    );
  }

  Future<void> _handleCopy(EnduranceProfileEntity profile) async {
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => CopyProfileDialog(
        originalProfileName: profile.name,
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      final authState = ref.read(authControllerProvider);
      if (authState.user != null) {
        final success = await ref.read(enduranceProfileControllerProvider.notifier)
            .copyProfile(
              profileId: profile.id,
              newName: result.trim(),
              userId: authState.user!.id,
            );

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Profile "${result.trim()}" created',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              ),
              backgroundColor: Theme.of(context).colorScheme.surface,
            ),
          );
        } else if (mounted) {
          // Show error message
          final profileState = ref.read(enduranceProfileControllerProvider);
          if (profileState.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  profileState.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
                ),
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _handleDelete(EnduranceProfileEntity profile) async {
    // Don't allow deleting default profile
    if (profile.isDefault) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteProfileDialog(profileName: profile.name),
    );

    if (confirmed == true) {
      final success = await ref.read(enduranceProfileControllerProvider.notifier)
          .deleteProfile(profile.id);
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Profile "${profile.name}" deleted',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            backgroundColor: Theme.of(context).colorScheme.surface,
          ),
        );
      } else if (mounted) {
        // Show error message
        final profileState = ref.read(enduranceProfileControllerProvider);
        if (profileState.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                profileState.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
              ),
              backgroundColor: Theme.of(context).colorScheme.errorContainer,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleStartTraining(EnduranceProfileEntity profile) async {
    // First select the profile in the controller
    ref.read(enduranceProfileControllerProvider.notifier).selectProfile(profile);
    
    // Step 1: Check BLE connection (existing logic)
    final deviceState = ref.read(deviceControllerProvider);
    final isConnected = deviceState.connectedDevices.isNotEmpty;

    if (!isConnected) {
      // Show device pairing dialog if not connected
      showDialog(
        context: context,
        builder: (BuildContext context) => const DevicePairingDialog(),
      );
      return;
    }

    // Step 2: Validate device data requirements (NEW)
    final validationService = ref.read(enduranceTrainingValidationServiceProvider);
    final dataValidationResult = await validationService.validateDeviceDataRequirements(profile);
    if (!dataValidationResult.isValid) {
      if (mounted) {
        // Special handling for percentage mode validation failures that can be resolved
        if (validationService.shouldShowActionableDialog(profile, dataValidationResult.errorMessage!) && profile.preferredDeviceId != null) {
          final deviceState = ref.read(trainingDeviceControllerProvider);
          final selectedDevice = deviceState.devices
              .where((device) => device.id == profile.preferredDeviceId)
              .firstOrNull;
          
          if (selectedDevice != null) {
            _showActionableValidationDialog(
              errorMessage: dataValidationResult.errorMessage!,
              deviceId: selectedDevice.id,
              deviceName: selectedDevice.nickname,
              profile: profile,
            );
          } else {
            _showTrainingErrorMessage(dataValidationResult.errorMessage!);
          }
        } else {
          // Regular error message for other validation failures
          _showTrainingErrorMessage(dataValidationResult.errorMessage!);
        }
      }
      return;
    }

    // Step 3: Initialize training mode BEFORE navigation to prevent flicker  
    final connectedDevice = deviceState.connectedDevices.isNotEmpty
        ? deviceState.connectedDevices.first
        : null;

    if (connectedDevice != null) {
      try {
        // Initialize and start training mode here on profile page (original working approach)
        final trainingController = ref.read(trainingModeControllerProvider.notifier);
        await trainingController.initializeWithDevice(connectedDevice.id);
        await trainingController.startTrainingMode(connectedDevice.id, trainingType: 'endurance');
        
        // Show tare dialog AFTER training is initialized but BEFORE navigation
        if (mounted) {
          _showTareDialog(connectedDevice.id);
        }
      } catch (e) {
        // Show error if training initialization fails
        if (mounted) {
          _showTrainingErrorMessage('Failed to start training: $e');
        }
      }
    }
  }

  /// Show the tare calibration dialog with current force readings
  void _showTareDialog(String deviceId) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing during tare
      builder: (BuildContext context) => PreTrainingTareDialog(
        onContinue: () async {
          Navigator.of(context).pop(); // Close dialog
          await _continueToTraining(deviceId);
        },
        onCancel: () async {
          Navigator.of(context).pop(); // Close dialog
          await _cancelTraining();
        },
      ),
    );
  }

  /// Continue to actual training after tare dialog
  Future<void> _continueToTraining(String deviceId) async {
    // Training is already initialized and running, just navigate to training session
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const TrainingSessionPage(trainingType: 'endurance'),
        ),
      );
    }
  }

  /// Cancel training and clean up
  Future<void> _cancelTraining() async {
    try {
      debugPrint('🚫 [EnduranceProfilePage] Cancel training called - stopping training mode');
      
      // Stop the endurance training session
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
      
      // Clear any unsaved sessions to prevent false completion detection
      trainingController.discardUnsavedSession();
      
      debugPrint('✅ [EnduranceProfilePage] Training mode stopped and unsaved session cleared');
    } catch (e) {
      // Handle cleanup error silently
      debugPrint('❌ [EnduranceProfilePage] Error cleaning up training mode: $e');
    }
  }

  /// Show actionable validation dialog for percentage mode failures that can be resolved
  void _showActionableValidationDialog({
    required String errorMessage,
    required String deviceId,
    required String deviceName,
    required EnduranceProfileEntity profile,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) => ActionableValidationDialog(
        errorMessage: errorMessage,
        deviceId: deviceId,
        deviceName: deviceName,
        profile: profile,
        onRetryTraining: _handleStartTraining,
      ),
    );
  }

  /// Handles drag and drop reordering of endurance profiles
  Future<void> _handleReorderProfiles(int oldIndex, int newIndex) async {
    try {
      final authState = ref.read(authControllerProvider);
      if (authState.user != null) {
        await ref.read(enduranceProfileControllerProvider.notifier)
            .reorderProfiles(oldIndex, newIndex, authState.user!.id);
      }
    } catch (e) {
      if (mounted) {
        _showTrainingErrorMessage('Failed to reorder profiles: $e');
      }
    }
  }

  /// Show error message for training start failures
  void _showTrainingErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
        ),
        backgroundColor: Theme.of(context).colorScheme.errorContainer,
        duration: const Duration(seconds: 5), // Longer duration for important messages
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Theme.of(context).colorScheme.onErrorContainer,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(enduranceProfileControllerProvider);
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondary,
            ],
          ),
        ),
        child: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fixed header section
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                          height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                          decoration: const BoxDecoration(
                            color: Colors.transparent,
                          ),
                          child: Icon(
                            Icons.fitness_center,
                            color: Theme.of(context).colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                          ),
                        ),
                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.smMd)),
                        Expanded(
                          child: Text(
                            AppStrings.trainings,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                                      ResponsiveUtils.responsiveFontScale(context),
                                  height: 1.0,
                                ),
                          ),
                        ),

                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                        const PairDeviceButton(),
                      ],
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),

                    // Scrollable profiles section
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            profileState.isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : EnduranceProfileSelector(
                                  onTap: _handleStartTraining,
                                  onEdit: _handleEdit,
                                  onCopy: _handleCopy,
                                  onDelete: _handleDelete,
                                  onReorder: _handleReorderProfiles,
                                ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            UnifiedBottomBar.backAndAdd(
              onBack: () => Navigator.of(context).pop(),
              onAdd: profileState.isLoading ? () {} : _handleAddProfile,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteProfileDialog extends StatelessWidget {
  final String profileName;

  const _DeleteProfileDialog({required this.profileName});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // Background blur
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5), // Dialog content blur
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 450,
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with Warning Icon
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.error.withValues(alpha: 0.2),
                            colorScheme.errorContainer.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Title
                    Text(
                      'Delete Profile',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                    // Description
                    Text(
                      'Are you sure you want to delete "$profileName"? This action cannot be undone.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                        fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Action Buttons
                    Row(
                      children: [
                        // Cancel Button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                              ),
                              side: BorderSide(
                                color: colorScheme.primary.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                        // Delete Button
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.error,
                              foregroundColor: colorScheme.onError,
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                              ),
                            ),
                            child: const Text(
                              'Delete',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

