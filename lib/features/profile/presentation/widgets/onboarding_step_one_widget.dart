import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/climbing_grade_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../controllers/onboarding_controller.dart';
import 'onboarding_form_field.dart';
import 'modals/date_picker_modal.dart';
import 'modals/gender_picker_modal.dart';
import 'modals/height_weight_picker_modal.dart';
import 'modals/climbing_grade_picker_modal.dart';

class OnboardingStepOneWidget extends ConsumerStatefulWidget {
  final VoidCallback? onContinue;
  
  const OnboardingStepOneWidget({
    super.key,
    this.onContinue,
  });

  @override
  ConsumerState<OnboardingStepOneWidget> createState() => _OnboardingStepOneWidgetState();
}

class _OnboardingStepOneWidgetState extends ConsumerState<OnboardingStepOneWidget> {
  late TextEditingController _fullNameController;
  late FocusNode _fullNameFocusNode;
  
  // Modal state tracking to prevent multiple overlapping modals
  bool _isModalOpen = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _fullNameFocusNode = FocusNode();
    
    // Load climbing grades on initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(onboardingControllerProvider.notifier).loadClimbingGrades();
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _fullNameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final onboardingState = ref.watch(onboardingControllerProvider);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.primaryContainer, // Auth gradient start
            colorScheme.secondary,        // Auth gradient end
          ],
        ),
        borderRadius: BorderRadius.circular(35),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - 
                          MediaQuery.of(context).padding.top - 
                          MediaQuery.of(context).padding.bottom - 48,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      'Tell us about yourself!',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 64),
                    
                    // Full Name Field
                    OnboardingTextFormField(
                      hint: 'full name',
                      controller: _fullNameController,
                      focusNode: _fullNameFocusNode,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (value) {
                        ref.read(onboardingControllerProvider.notifier).updateFullName(value);
                      },
                    ),
                    const SizedBox(height: 24),
                    
                    // Birth Date Field
                    OnboardingFormField(
                      hint: 'birthdate',
                      value: onboardingState.getBirthDateDisplay(),
                      onTap: () => _showDatePicker(context),
                    ),
                    const SizedBox(height: 24),
                    
                    // Gender Field
                    OnboardingFormField(
                      hint: 'gender',
                      value: onboardingState.getGenderDisplay(),
                      onTap: () => _showGenderPicker(context),
                    ),
                    const SizedBox(height: 24),
                    
                    // Height & Weight Field
                    OnboardingFormField(
                      hint: 'height & weight',
                      value: onboardingState.getHeightWeightDisplay(),
                      onTap: () => _showHeightWeightPicker(context),
                    ),
                    const SizedBox(height: 24),
                    
                    // Bouldering Field
                    OnboardingFormField(
                      hint: 'bouldering',
                      value: onboardingState.getBoulderingDisplay(),
                      onTap: () => _showBoulderingPicker(context),
                    ),
                    const SizedBox(height: 24),
                    
                    // Sport Climbing Field
                    OnboardingFormField(
                      hint: 'sport',
                      value: onboardingState.getSportClimbingDisplay(),
                      onTap: () => _showSportClimbingPicker(context),
                    ),
                    
                    const Spacer(),
                    
                    // Continue Button
                    _buildContinueButton(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final onboardingState = ref.watch(onboardingControllerProvider);
    final isValid = onboardingState.isFormValid;
    
    return Container(
      width: double.infinity,
      height: 60,
      margin: const EdgeInsets.only(bottom: 26),
      child: ElevatedButton(
        onPressed: isValid ? () => widget.onContinue?.call() : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isValid 
              ? colorScheme.secondaryContainer.withValues(alpha: 0.5) 
              : colorScheme.surface.withValues(alpha: 0.2),
          foregroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        child: Text(
          'continue',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    final currentState = ref.read(onboardingControllerProvider);
    
    // Set default if no value exists
    if (currentState.birthDate == null) {
      final defaultDate = DateTime.now().subtract(const Duration(days: 365 * 25));
      ref.read(onboardingControllerProvider.notifier).updateBirthDate(defaultDate);
    }
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }
    
    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => DatePickerModal(
        initialDate: ref.read(onboardingControllerProvider).birthDate,
        onDateChanged: (date) {
          ref.read(onboardingControllerProvider.notifier).updateBirthDate(date);
        },
      ),
    );
    
    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }

  void _showGenderPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    final currentState = ref.read(onboardingControllerProvider);
    
    // Set default if no value exists
    if (currentState.gender == null) {
      ref.read(onboardingControllerProvider.notifier).updateGender(const Gender.male());
    }
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }
    
    await showCupertinoModalPopup(
      context: context,
        builder: (modalContext) => GenderPickerModal(
          initialGender: ref.read(onboardingControllerProvider).gender,
          onGenderChanged: (gender) {
            ref.read(onboardingControllerProvider.notifier).updateGender(gender);
          },
        ),
      );
    
    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }

  void _showHeightWeightPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    final state = ref.read(onboardingControllerProvider);
    
    // Set defaults if no values exist
    if (state.height == null) {
      ref.read(onboardingControllerProvider.notifier).updateHeight(170.0);
    }
    if (state.weight == null) {
      ref.read(onboardingControllerProvider.notifier).updateWeight(70.0);
    }
    
    final updatedState = ref.read(onboardingControllerProvider);
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }
    
    await showCupertinoModalPopup(
      context: context,
        builder: (modalContext) => HeightWeightPickerModal(
          initialHeight: updatedState.height,
          initialWeight: updatedState.weight,
          isMetric: updatedState.isMetric,
          onHeightChanged: (height) {
            ref.read(onboardingControllerProvider.notifier).updateHeight(height);
          },
          onWeightChanged: (weight) {
            ref.read(onboardingControllerProvider.notifier).updateWeight(weight);
          },
          onToggleUnits: () {
            ref.read(onboardingControllerProvider.notifier).toggleUnits();
          },
        ),
      );
    
    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }

  void _showBoulderingPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    final state = ref.read(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    
    if (state.climbingGrades == null) {
      await controller.loadClimbingGrades();
    }
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    const boulderingType = ClimbingType.bouldering();
    final availableGrades = state.climbingGrades?[boulderingType] ?? {};
    
    // Set defaults if no values exist
    if (state.boulderingScale == null && availableGrades.isNotEmpty) {
      final defaultScale = availableGrades.keys.first;
      final defaultGrade = availableGrades[defaultScale]?.first;
      controller.updateBoulderingScale(defaultScale);
      controller.updateBoulderingGrade(defaultGrade);
    }
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }
    
    await showCupertinoModalPopup(
      context: context,
        builder: (modalContext) => ClimbingGradePickerModal(
          climbingType: boulderingType,
          initialScale: state.boulderingScale,
          initialGrade: state.boulderingGrade,
          availableGrades: availableGrades,
          onScaleChanged: (scale) {
            controller.updateBoulderingScale(scale);
          },
          onGradeChanged: (grade) {
            controller.updateBoulderingGrade(grade);
          },
        ),
      );
    
    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }

  void _showSportClimbingPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    final state = ref.read(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    
    if (state.climbingGrades == null) {
      await controller.loadClimbingGrades();
    }
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    const sportClimbingType = ClimbingType.sportClimbing();
    final availableGrades = state.climbingGrades?[sportClimbingType] ?? {};
    
    // Set defaults if no values exist
    if (state.sportClimbingScale == null && availableGrades.isNotEmpty) {
      final defaultScale = availableGrades.keys.first;
      final defaultGrade = availableGrades[defaultScale]?.first;
      controller.updateSportClimbingScale(defaultScale);
      controller.updateSportClimbingGrade(defaultGrade);
    }
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }
    
    await showCupertinoModalPopup(
      context: context,
        builder: (modalContext) => ClimbingGradePickerModal(
          climbingType: sportClimbingType,
          initialScale: state.sportClimbingScale,
          initialGrade: state.sportClimbingGrade,
          availableGrades: availableGrades,
          onScaleChanged: (scale) {
            controller.updateSportClimbingScale(scale);
          },
          onGradeChanged: (grade) {
            controller.updateSportClimbingGrade(grade);
          },
        ),
      );
    
    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }
}