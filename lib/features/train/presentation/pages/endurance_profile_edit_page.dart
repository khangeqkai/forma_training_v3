import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../core/widgets/standardized_save_button.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../widgets/sets_and_reps_section.dart';
import '../widgets/duration_section.dart';
import '../widgets/target_hands_selector.dart';
import '../widgets/profile_text_field.dart';

class EnduranceProfileEditPage extends ConsumerStatefulWidget {
  final EnduranceProfileEntity profile;

  const EnduranceProfileEditPage({
    super.key,
    required this.profile,
  });

  @override
  ConsumerState<EnduranceProfileEditPage> createState() =>
      _EnduranceProfileEditPageState();
}

class _EnduranceProfileEditPageState
    extends ConsumerState<EnduranceProfileEditPage> {
  late TextEditingController _nameController;
  late TextEditingController _maxPowerController;
  late TextEditingController _workDurationController;
  late int _workMinutes;
  late int _workSeconds;
  late TextEditingController _restDurationController;
  int _restMinutes = 0;
  int _restSeconds = 20;
  late int _reps;
  late int _sets;
  late TargetHands _selectedTargetHands;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _maxPowerController = TextEditingController(
        text: widget.profile.maxPowerPercentage.toString());
    _workDurationController = TextEditingController(
        text: widget.profile.workDurationSeconds.toString());
    _workMinutes = widget.profile.workDurationSeconds ~/ 60;
    _workSeconds = widget.profile.workDurationSeconds % 60;
    _restDurationController = TextEditingController(
        text: widget.profile.restDurationSeconds.toString());
    _restMinutes = widget.profile.restDurationSeconds ~/ 60;
    _restSeconds = widget.profile.restDurationSeconds % 60;
    _reps = widget.profile.reps;
    _sets = widget.profile.sets;
    _selectedTargetHands = widget.profile.targetHands;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _maxPowerController.dispose();
    _workDurationController.dispose();
    _restDurationController.dispose();
    super.dispose();
  }


  void _saveProfile() {
    final updatedProfile = widget.profile.copyWith(
      name: _nameController.text.trim(),
      maxPowerPercentage: int.tryParse(_maxPowerController.text) ?? 40,
      workDurationSeconds: int.tryParse(_workDurationController.text) ?? 40,
      restDurationSeconds: int.tryParse(_restDurationController.text) ?? 20,
      reps: _reps,
      sets: _sets,
      targetHands: _selectedTargetHands,
    );

    // TODO: Save the profile to storage/state management
    Navigator.of(context).pop(updatedProfile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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

                    // Form fields
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            ProfileTextField(
                              controller: _nameController,
                              label: 'Profile Name',
                              icon: Icons.label,
                            ),
                            SizedBox(
                                height: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.lg)),

                            // Sets and Reps section - after profile name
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
                            ProfileTextField(
                              controller: _maxPowerController,
                              label: 'Max Power (%)',
                              icon: Icons.bolt,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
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
                            SizedBox(
                                height: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.xxl)), // Space for bottom save button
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
            ),
          ],
        ),
      ),
    );
  }

}
