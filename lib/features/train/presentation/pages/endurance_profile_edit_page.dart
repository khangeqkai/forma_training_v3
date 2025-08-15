import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../core/widgets/standardized_save_button.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../controllers/endurance_profile_controller.dart';
import '../widgets/sets_and_reps_section.dart';
import '../widgets/duration_section.dart';
import '../widgets/power_percentage_section.dart';
import '../widgets/target_hands_selector.dart';
import '../widgets/profile_text_field.dart';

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
  late int _maxPowerPercentage;
  late int _manualPowerKg;
  late PowerMode _powerMode;
  late TextEditingController _workDurationController;
  late int _workMinutes;
  late int _workSeconds;
  late TextEditingController _restDurationController;
  int _restMinutes = 0;
  int _restSeconds = 20;
  late TextEditingController _restBetweenSetsController;
  late int _restBetweenSetsMinutes;
  late int _restBetweenSetsSeconds;
  late int _reps;
  late int _sets;
  late TargetHands _selectedTargetHands;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _maxPowerPercentage = widget.profile.maxPowerPercentage;
    _manualPowerKg = widget.profile.manualPowerKg;
    _powerMode = widget.profile.powerMode;
    _workDurationController = TextEditingController(
        text: widget.profile.workDurationSeconds.toString());
    _workMinutes = widget.profile.workDurationSeconds ~/ 60;
    _workSeconds = widget.profile.workDurationSeconds % 60;
    _restDurationController = TextEditingController(
        text: widget.profile.restDurationSeconds.toString());
    _restMinutes = widget.profile.restDurationSeconds ~/ 60;
    _restSeconds = widget.profile.restDurationSeconds % 60;
    _restBetweenSetsController = TextEditingController(
        text: widget.profile.restBetweenSetsSeconds.toString());
    _restBetweenSetsMinutes = widget.profile.restBetweenSetsSeconds ~/ 60;
    _restBetweenSetsSeconds = widget.profile.restBetweenSetsSeconds % 60;
    _reps = widget.profile.reps;
    _sets = widget.profile.sets;
    _selectedTargetHands = widget.profile.targetHands;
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

    final updatedProfile = widget.profile.copyWith(
      name: _nameController.text.trim(),
      maxPowerPercentage: _maxPowerPercentage,
      manualPowerKg: _manualPowerKg,
      powerMode: _powerMode,
      workDurationSeconds: int.tryParse(_workDurationController.text) ?? 40,
      restDurationSeconds: int.tryParse(_restDurationController.text) ?? 20,
      restBetweenSetsSeconds: int.tryParse(_restBetweenSetsController.text) ?? 300,
      reps: _reps,
      sets: _sets,
      targetHands: _selectedTargetHands,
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
                            // Sets and Reps section
                            SetsAndRepsSection(
                              sets: _sets,
                              reps: _reps,
                              onSetsChanged: (newSets) {
                                setState(() {
                                  _sets = newSets;
                                });
                              },
                              onRepsChanged: (newReps) {
                                setState(() {
                                  _reps = newReps;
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
                            // Work Duration section - minutes and seconds
                            DurationSection(
                              title: 'Work Duration',
                              minutes: _workMinutes,
                              seconds: _workSeconds,
                              onMinutesChanged: (newMinutes) {
                                setState(() {
                                  _workMinutes = newMinutes;
                                  _workDurationController.text =
                                      ((_workMinutes * 60) + _workSeconds).toString();
                                });
                              },
                              onSecondsChanged: (newSeconds) {
                                setState(() {
                                  _workSeconds = newSeconds;
                                  _workDurationController.text =
                                      ((_workMinutes * 60) + _workSeconds).toString();
                                });
                              },
                            ),
                            SizedBox(
                                height: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.lg)),
                            // Rest Duration section - minutes and seconds
                            DurationSection(
                              title: 'Rest Duration',
                              minutes: _restMinutes,
                              seconds: _restSeconds,
                              onMinutesChanged: (newMinutes) {
                                setState(() {
                                  _restMinutes = newMinutes;
                                  _restDurationController.text =
                                      ((_restMinutes * 60) + _restSeconds).toString();
                                });
                              },
                              onSecondsChanged: (newSeconds) {
                                setState(() {
                                  _restSeconds = newSeconds;
                                  _restDurationController.text =
                                      ((_restMinutes * 60) + _restSeconds).toString();
                                });
                              },
                            ),
                            SizedBox(
                                height: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.lg)),
                            PowerPercentageSection(
                              title: 'Power Target',
                              powerMode: _powerMode,
                              percentage: _maxPowerPercentage,
                              manualKg: _manualPowerKg,
                              onPowerModeChanged: (newMode) {
                                setState(() {
                                  _powerMode = newMode;
                                });
                              },
                              onPercentageChanged: (newPercentage) {
                                setState(() {
                                  _maxPowerPercentage = newPercentage;
                                });
                              },
                              onManualKgChanged: (newKg) {
                                setState(() {
                                  _manualPowerKg = newKg;
                                });
                              },
                            ),
                            SizedBox(
                                height: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.md)),
                            TargetHandsSelector(
                              selectedTargetHands: _selectedTargetHands,
                              onTargetHandsChanged: (targetHand) {
                                setState(() {
                                  _selectedTargetHands = targetHand;
                                });
                              },
                            ),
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
