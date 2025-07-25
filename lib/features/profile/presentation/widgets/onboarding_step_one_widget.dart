import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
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
  ConsumerState<OnboardingStepOneWidget> createState() =>
      _OnboardingStepOneWidgetState();
}

class _OnboardingStepOneWidgetState
    extends ConsumerState<OnboardingStepOneWidget> {
  late TextEditingController _fullNameController;
  late TextEditingController _usernameController;
  late FocusNode _fullNameFocusNode;
  late FocusNode _usernameFocusNode;

  // Modal state tracking to prevent multiple overlapping modals
  bool _isModalOpen = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _usernameController = TextEditingController();
    _fullNameFocusNode = FocusNode();
    _usernameFocusNode = FocusNode();

    // Load climbing grades on initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(onboardingControllerProvider.notifier).loadClimbingGrades();
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _fullNameFocusNode.dispose();
    _usernameFocusNode.dispose();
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
            colorScheme.secondary, // Auth gradient end
          ],
        ),
        borderRadius: BorderRadius.circular(35),
      ),
      child: SafeArea(
        bottom: false, // Don't apply SafeArea to bottom - let button position itself
        child: Padding(
          padding: AppEdgeInsets.lg,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom -
                    (AppSpacing.lg * 2), // Account for padding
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
              AppSizedBox.heightXl,

              // Full Name Field
                    OnboardingTextFormField(
                      hint: 'full name',
                      controller: _fullNameController,
                      focusNode: _fullNameFocusNode,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (value) {
                        ref
                            .read(onboardingControllerProvider.notifier)
                            .updateFullName(value);
                      },
                    ),
                    AppSizedBox.heightLg,

                    // Username Field with real-time validation
                    Stack(
                      children: [
                        OnboardingTextFormField(
                          hint: 'username',
                          controller: _usernameController,
                          focusNode: _usernameFocusNode,
                          onChanged: (value) {
                            ref
                                .read(onboardingControllerProvider.notifier)
                                .updateUsername(value);
                          },
                        ),
                        // Loading/validation indicator
                        if (onboardingState.username.isNotEmpty)
                          Positioned(
                            right: 16,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: _buildUsernameStatusIcon(),
                            ),
                          ),
                      ],
                    ),
                    // Username error text with dynamic spacing
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: () {
                        final validationMessage = ref.read(onboardingControllerProvider.notifier).validateUsername();
                        return (onboardingState.username.isNotEmpty && validationMessage != null && validationMessage.isNotEmpty) ? 24.0 : 0.0;
                      }(),
                      child: () {
                        final validationMessage = ref.read(onboardingControllerProvider.notifier).validateUsername();
                        return (onboardingState.username.isNotEmpty && validationMessage != null && validationMessage.isNotEmpty)
                            ? Padding(
                                padding: const EdgeInsets.only(left: AppSpacing.lg + AppSpacing.xs, top: AppSpacing.sm),
                                child: Text(
                                  validationMessage,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: onboardingState.isUsernameAvailable && !onboardingState.isCheckingUsername
                                            ? colorScheme.primary.withValues(alpha: 0.6)
                                            : colorScheme.secondaryContainer,
                                        fontSize: 12,
                                      ),
                                ),
                              )
                            : const SizedBox.shrink();
                      }(),
                    ),
                    AppSizedBox.heightLg,

                    // Birth Date Field
                    OnboardingFormField(
                      hint: 'birthdate',
                      value: onboardingState.getBirthDateDisplay(),
                      onTap: () => _showDatePicker(context),
                    ),
                    AppSizedBox.heightLg,

                    // Gender Field
                    OnboardingFormField(
                      hint: 'gender',
                      value: onboardingState.getGenderDisplay(),
                      onTap: () => _showGenderPicker(context),
                    ),
                    AppSizedBox.heightLg,

                    // Height & Weight Field
                    OnboardingFormField(
                      hint: 'height & weight',
                      value: onboardingState.getHeightWeightDisplay(),
                      onTap: () => _showHeightWeightPicker(context),
                    ),
                    AppSizedBox.heightLg,

                    // Bouldering Field
                    OnboardingFormField(
                      hint: 'bouldering',
                      value: onboardingState.getBoulderingDisplay(),
                      onTap: () => _showBoulderingPicker(context),
                    ),
                    AppSizedBox.heightLg,

                    // Sport Climbing Field
                    OnboardingFormField(
                      hint: 'sport',
                      value: onboardingState.getSportClimbingDisplay(),
                      onTap: () => _showSportClimbingPicker(context),
                    ),
              AppSizedBox.heightMd,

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
    
    print('🐛 [BUTTON] Continue button - isValid: $isValid');
    
    // Use responsive design system
    final isSmallScreen = ResponsiveUtils.isSmallMobile(context);
    final centerHeight = isSmallScreen 
        ? AppSpacing.navButtonHeightSmall 
        : AppSpacing.navButtonHeightStandard;
    final preferredWidth = isSmallScreen 
        ? AppSpacing.navCenterWidthSmall 
        : AppSpacing.navCenterWidthStandard;
    final sideSpacing = ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd);
    final buttonSpacing = isSmallScreen 
        ? AppSpacing.navigationButtonSpacing 
        : AppSpacing.buttonSpace;

    // Match main navigation positioning exactly
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    
    return Container(
      height: centerHeight + AppSpacing.xl, // Extra height for bottom margin
      margin: EdgeInsets.only(
        left: sideSpacing,
        right: sideSpacing,
        bottom: bottomPadding + AppSpacing.sm, // Match main navigation positioning
      ),
      child: Stack(
        children: [
          // Position the button exactly like the middle bar in navigation
          Positioned(
            left: buttonSpacing,
            right: buttonSpacing,
            bottom: 0, // Match exact navigation bar positioning
            height: centerHeight,
            child: Center(
              child: Container(
                width: preferredWidth,
                height: centerHeight,
                decoration: ShapeDecoration(
                  color: isValid
                      ? colorScheme.surface
                      : colorScheme.surface.withValues(alpha: 0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(35),
                  ),
                  shadows: isValid ? [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                      spreadRadius: 0,
                    ),
                  ] : [],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isValid ? () {
                      print('🐛 [CONTINUE] Button tapped - calling onContinue');
                      widget.onContinue?.call();
                    } : () {
                      print('🐛 [CONTINUE] Button tapped but form is invalid');
                    },
                    borderRadius: BorderRadius.circular(35),
                    child: Center(
                      child: Text(
                        'continue',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: isValid
                                  ? colorScheme.onSurface
                                  : colorScheme.onSurface.withValues(alpha: 0.5),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsernameStatusIcon() {
    final onboardingState = ref.watch(onboardingControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;

    if (onboardingState.isCheckingUsername) {
      return SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            colorScheme.primary.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    if (onboardingState.usernameError != null) {
      return Icon(
        Icons.error_outline,
        size: 20,
        color: colorScheme.secondaryContainer,
      );
    }

    if (onboardingState.isUsernameAvailable) {
      return Icon(
        Icons.check_circle_outline,
        size: 20,
        color: colorScheme.primary.withValues(alpha: 0.6),
      );
    }

    return const SizedBox.shrink();
  }

  void _showDatePicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    _usernameFocusNode.unfocus();
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    final currentState = ref.read(onboardingControllerProvider);

    // Set default if no value exists
    if (currentState.birthDate == null) {
      final defaultDate =
          DateTime.now().subtract(const Duration(days: 365 * 25));
      ref
          .read(onboardingControllerProvider.notifier)
          .updateBirthDate(defaultDate);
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
      _usernameFocusNode.unfocus();
    }
  }

  void _showGenderPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    _usernameFocusNode.unfocus();
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    final currentState = ref.read(onboardingControllerProvider);

    // Set default if no value exists
    if (currentState.gender == null) {
      ref
          .read(onboardingControllerProvider.notifier)
          .updateGender(const Gender.male());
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
      _usernameFocusNode.unfocus();
    }
  }

  void _showHeightWeightPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    _usernameFocusNode.unfocus();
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
      _usernameFocusNode.unfocus();
    }
  }

  void _showBoulderingPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    _usernameFocusNode.unfocus();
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
      _usernameFocusNode.unfocus();
    }
  }

  void _showSportClimbingPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _fullNameFocusNode.unfocus();
    _usernameFocusNode.unfocus();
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
      _usernameFocusNode.unfocus();
    }
  }
}
