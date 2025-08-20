import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../core/widgets/standardized_save_button.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../controllers/endurance_profile_controller.dart';
import '../providers/max_pull_session_providers.dart';
import '../widgets/duration_section.dart';
import '../widgets/power_target_dropdown_section.dart';
import '../widgets/sets_configuration_section.dart';
import '../widgets/work_rest_duration_section.dart';
import '../widgets/target_hands_selector.dart';
import '../widgets/profile_text_field.dart';
import '../widgets/device_selector_widget.dart';

class EnduranceProfileEditPage extends ConsumerStatefulWidget {
  final EnduranceProfileEntity profile;
  final bool isNewProfile;

  const EnduranceProfileEditPage({
    super.key,
    required this.profile,
    this.isNewProfile = false,
  });

  @override
  ConsumerState<EnduranceProfileEditPage> createState() =>
      _EnduranceProfileEditPageState();
}

class _EnduranceProfileEditPageState
    extends ConsumerState<EnduranceProfileEditPage> {
  late TextEditingController _nameController;
  late int _manualPowerKg;
  late PowerMode _powerMode;
  late TextEditingController _workDurationController;
  late TextEditingController _restDurationController;
  late TextEditingController _restBetweenSetsController;
  late int _restBetweenSetsMinutes;
  late int _restBetweenSetsSeconds;
  late List<SetConfig> _setsConfig;
  late TargetHands _selectedTargetHands;
  String? _selectedDeviceId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _manualPowerKg = widget.profile.manualPowerKg;
    _powerMode = widget.profile.powerMode;
    _workDurationController = TextEditingController(
        text: widget.profile.workDurationSeconds.toString());
    _restDurationController = TextEditingController(
        text: widget.profile.restDurationSeconds.toString());
    _restBetweenSetsController = TextEditingController(
        text: widget.profile.restBetweenSetsSeconds.toString());
    _restBetweenSetsMinutes = widget.profile.restBetweenSetsSeconds ~/ 60;
    _restBetweenSetsSeconds = widget.profile.restBetweenSetsSeconds % 60;
    _setsConfig = List<SetConfig>.from(widget.profile.setsConfig);
    _selectedTargetHands = widget.profile.targetHands;
    _selectedDeviceId = widget.profile.preferredDeviceId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _workDurationController.dispose();
    _restDurationController.dispose();
    _restBetweenSetsController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final authState = ref.read(authControllerProvider);
    if (authState.user == null) return;

    // Validate required fields
    if (_nameController.text.trim().isEmpty) {
      _showErrorMessage('Profile name is required');
      return;
    }

    // For non-manual power modes, require device selection
    if (_powerMode != PowerMode.manual && _selectedDeviceId == null) {
      _showErrorMessage('Please select a training device for percentage-based power targets');
      return;
    }

    // Validate device has sufficient data for target hands (only for percentage modes)
    if (_powerMode != PowerMode.manual && _selectedDeviceId != null) {
      final deviceState = ref.read(trainingDeviceControllerProvider);
      final selectedDevice = deviceState.devices
          .where((device) => device.id == _selectedDeviceId)
          .firstOrNull;

      if (selectedDevice != null) {
        final validationUseCase = ref.read(validateDeviceHandDataUsecaseProvider);
        final validationResult = await validationUseCase.call(
          userId: authState.user!.id,
          deviceId: selectedDevice.id,
          deviceName: selectedDevice.nickname,
          targetHands: _selectedTargetHands,
        );

        final result = validationResult.fold(
          (failure) {
            _showErrorMessage('Failed to validate device data: ${failure.message}');
            return null;
          },
          (result) => result,
        );

        // If validation failed or returned null, don't continue
        if (result == null || !result.isValid) {
          if (result?.errorMessage != null) {
            _showErrorMessage(result!.errorMessage!);
          }
          return;
        }
      }
    }

    final updatedProfile = widget.profile.copyWith(
      name: _nameController.text.trim(),
      manualPowerKg: _manualPowerKg,
      powerMode: _powerMode,
      workDurationSeconds: int.tryParse(_workDurationController.text) ?? 20,
      restDurationSeconds: int.tryParse(_restDurationController.text) ?? 20,
      restBetweenSetsSeconds: int.tryParse(_restBetweenSetsController.text) ?? 300,
      setsConfig: _setsConfig,
      targetHands: _selectedTargetHands,
      preferredDeviceId: _selectedDeviceId,
    );

    // Save the profile to database - create if new, update if existing
    final success = widget.isNewProfile
        ? await ref.read(enduranceProfileControllerProvider.notifier)
            .createProfile(
              userId: authState.user!.id,
              profile: updatedProfile,
            )
        : await ref.read(enduranceProfileControllerProvider.notifier)
            .updateProfile(
              userId: authState.user!.id,
              profile: updatedProfile,
            );

    if (success && mounted) {
      Navigator.of(context).pop(updatedProfile);
    } else if (mounted) {
      // Show error message
      final profileState = ref.read(enduranceProfileControllerProvider);
      if (profileState.error != null) {
        _showErrorMessage(profileState.error!);
      }
    }
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
        ),
        backgroundColor: Theme.of(context).colorScheme.errorContainer,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Container(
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
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.pageContent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.pageContent)),

                      // Header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: ResponsiveUtils.responsiveIconSize(
                                context, AppIconSizes.extraLarge),
                            height: ResponsiveUtils.responsiveIconSize(
                                context, AppIconSizes.extraLarge),
                            decoration: const BoxDecoration(
                              color: Colors.transparent,
                            ),
                            child: Icon(
                              Icons.edit,
                              color: Theme.of(context).colorScheme.primary,
                              size: ResponsiveUtils.responsiveIconSize(
                                  context, AppIconSizes.large),
                            ),
                          ),
                          SizedBox(
                              width: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.smMd)),
                          Expanded(
                            child: Text(
                              'Edit Profile',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontSize: Theme.of(context)
                                            .textTheme
                                            .headlineSmall!
                                            .fontSize! *
                                        ResponsiveUtils.responsiveFontScale(
                                            context),
                                    height: 1.0,
                                  ),
                            ),
                          ),
                          SizedBox(
                              width: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.smMd)),
                          const PairDeviceButton(),
                        ],
                      ),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.chartBaseline)),

                      // Fixed Profile Name field (non-scrolling)
                      ProfileTextField(
                        controller: _nameController,
                        label: 'Profile Name',
                        icon: Icons.label,
                      ),
                      
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.md)),

                      // Scrollable form fields
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              // Work and Rest Duration section (side by side)
                              WorkRestDurationSection(
                                workDurationSeconds: int.tryParse(_workDurationController.text) ?? 20,
                                restDurationSeconds: int.tryParse(_restDurationController.text) ?? 20,
                                onWorkDurationChanged: (newWorkDuration) {
                                  setState(() {
                                    _workDurationController.text = newWorkDuration.toString();
                                  });
                                },
                                onRestDurationChanged: (newRestDuration) {
                                  setState(() {
                                    _restDurationController.text = newRestDuration.toString();
                                  });
                                },
                              ),
                              SizedBox(
                                  height: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.lg)),
                              
                              // Power Target section
                              PowerTargetDropdownSection(
                                powerMode: _powerMode,
                                percentage: 40, // This field is no longer used but widget expects it
                                manualKg: _manualPowerKg,
                                onPowerModeChanged: (newMode) {
                                  setState(() {
                                    _powerMode = newMode;
                                    // Note: Do not auto-select device - require explicit user choice
                                  });
                                },
                              ),
                              SizedBox(
                                  height: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.lg)),

                              // Device Selector - only show for percentage-based power modes
                              if (_powerMode != PowerMode.manual) ...[
                                DeviceSelectorWidget(
                                  selectedDeviceId: _selectedDeviceId,
                                  onDeviceSelected: (deviceId) {
                                    setState(() {
                                      _selectedDeviceId = deviceId;
                                    });
                                  },
                                ),
                                SizedBox(
                                    height: ResponsiveUtils.responsiveSpacing(
                                        context, AppSpacing.lg)),
                              ],
                              
                              // Sets Configuration (combined reps and power management)
                              SetsConfigurationSection(
                                setsConfig: _setsConfig,
                                powerMode: _powerMode,
                                manualPowerKg: _manualPowerKg,
                                onSetsConfigChanged: (newSetsConfig) {
                                  setState(() {
                                    _setsConfig = newSetsConfig;
                                  });
                                },
                              ),
                              SizedBox(
                                  height: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.lg)),
                              
                              // Rest Between Sets section
                              DurationSection(
                                title: 'Rest Between Sets',
                                minutes: _restBetweenSetsMinutes,
                                seconds: _restBetweenSetsSeconds,
                                onMinutesChanged: (newMinutes) {
                                  setState(() {
                                    _restBetweenSetsMinutes = newMinutes;
                                    _restBetweenSetsController.text =
                                        ((_restBetweenSetsMinutes * 60) + _restBetweenSetsSeconds).toString();
                                  });
                                },
                                onSecondsChanged: (newSeconds) {
                                  setState(() {
                                    _restBetweenSetsSeconds = newSeconds;
                                    _restBetweenSetsController.text =
                                        ((_restBetweenSetsMinutes * 60) + _restBetweenSetsSeconds).toString();
                                  });
                                },
                              ),
                              SizedBox(
                                  height: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.lg)),
                              
                              
                              TargetHandsSelector(
                                selectedTargetHands: _selectedTargetHands,
                                onTargetHandsChanged: (targetHand) {
                                  setState(() {
                                    _selectedTargetHands = targetHand;
                                  });
                                },
                              ),
                              SizedBox(
                                  height: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.lg)),
                              
                              // Extra padding for save button - needs 100px minimum to avoid overlap
                              SizedBox(
                                  height: ResponsiveUtils.responsiveSpacing(
                                      context, 100)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              StandardizedBackButton(
                onPressed: () => Navigator.of(context).pop(),
              ),
              StandardizedSaveButton(
                onPressed: _saveProfile,
                backgroundColor: Theme.of(context).colorScheme.surface,
                useGradient: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}