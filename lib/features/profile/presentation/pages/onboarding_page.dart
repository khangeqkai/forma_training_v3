import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/config/defaults.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../controllers/profile_controller.dart';
import '../widgets/name_input_widget.dart';
import '../widgets/date_of_birth_widget.dart';
import '../widgets/gender_selector_widget.dart';
import '../widgets/physical_stats_widget.dart';
import '../widgets/unit_toggle_widget.dart';
import '../widgets/dual_climbing_grade_selector_widget.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  
  // Form data
  String _name = '';
  DateTime? _dateOfBirth;
  Gender _gender = const Gender.male();
  double _weight = AppDefaults.weightKg;
  double _height = AppDefaults.heightCm;
  
  // Dual climbing grades
  String? _boulderingScale;
  String? _boulderingGrade;
  String? _sportClimbingScale;
  String? _sportClimbingGrade;
  

  final _nameFormKey = GlobalKey<FormState>();
  final _dobFormKey = GlobalKey<FormState>();
  final _physicalStatsFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text(AppStrings.completeOnboarding),
        backgroundColor: colorScheme.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildProgressIndicator(context),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentStep = index;
                });
              },
              children: [
                _buildNameStep(),
                _buildDateOfBirthStep(),
                _buildGenderStep(),
                _buildUnitsStep(),
                _buildPhysicalStatsStep(),
                _buildClimbingGradeStep(),
              ],
            ),
          ),
          _buildNavigationButtons(context),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: AppEdgeInsets.md,
      child: Row(
        children: List.generate(6, (index) {
          final isActive = index <= _currentStep;
          
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: index < 5 ? AppSpacing.sm : 0),
              height: 4,
              decoration: BoxDecoration(
                color: isActive 
                    ? colorScheme.primary 
                    : colorScheme.surfaceContainerHighest,
                borderRadius: AppBorderRadii.small,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNameStep() {
    return Center(
      child: SingleChildScrollView(
        padding: AppEdgeInsets.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What\'s your name?',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSizedBox.heightSm,
            Text(
              'We\'ll use this to personalize your experience.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSizedBox.heightXl,
            NameInputWidget(
              formKey: _nameFormKey,
              initialValue: _name.isNotEmpty ? _name : null,
              onNameChanged: (name) => setState(() => _name = name),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateOfBirthStep() {
    return Center(
      child: SingleChildScrollView(
        padding: AppEdgeInsets.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'When were you born?',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSizedBox.heightSm,
            Text(
              'This helps us provide age-appropriate recommendations.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSizedBox.heightXl,
            DateOfBirthWidget(
              formKey: _dobFormKey,
              initialValue: _dateOfBirth,
              onDateChanged: (date) => setState(() => _dateOfBirth = date),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderStep() {
    return Center(
      child: SingleChildScrollView(
        padding: AppEdgeInsets.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What\'s your gender?',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSizedBox.heightSm,
            Text(
              'This helps us calculate accurate fitness metrics.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSizedBox.heightXl,
            GenderSelectorWidget(
              selectedGender: _gender,
              onGenderChanged: (gender) => setState(() => _gender = gender),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitsStep() {
    return Center(
      child: SingleChildScrollView(
        padding: AppEdgeInsets.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose your preferred units',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSizedBox.heightSm,
            Text(
              'You can change this anytime in settings.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSizedBox.heightXl,
            const UnitToggleWidget(isOnboarding: true),
          ],
        ),
      ),
    );
  }

  Widget _buildPhysicalStatsStep() {
    final profileState = ref.watch(profileControllerProvider);
    
    return Center(
      child: SingleChildScrollView(
        padding: AppEdgeInsets.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSizedBox.heightLg,
            Text(
              'Physical Information',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSizedBox.heightSm,
            Text(
              'Help us personalize your fitness journey.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSizedBox.heightXl,
            PhysicalStatsWidget(
              formKey: _physicalStatsFormKey,
              initialWeight: _weight,
              initialHeight: _height,
              onWeightChanged: (weight) => setState(() => _weight = weight),
              onHeightChanged: (height) => setState(() => _height = height),
            ),
            if (profileState.error != null) ...[
              AppSizedBox.heightMd,
              Container(
                padding: AppEdgeInsets.sm,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: AppBorderRadii.medium,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                      size: 20,
                    ),
                    AppSizedBox.widthSm,
                    Expanded(
                      child: Text(
                        profileState.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            AppSizedBox.heightLg,
          ],
        ),
      ),
    );
  }

  Widget _buildClimbingGradeStep() {
    return Center(
      child: SingleChildScrollView(
        padding: AppEdgeInsets.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSizedBox.heightLg,
            Text(
              'Your climbing grades',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSizedBox.heightSm,
            Text(
              'Tell us your highest grades in bouldering and sport climbing to help us tailor your training.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSizedBox.heightXl,
            DualClimbingGradeSelectorWidget(
              initialBoulderingScale: _boulderingScale,
              initialBoulderingGrade: _boulderingGrade,
              initialSportClimbingScale: _sportClimbingScale,
              initialSportClimbingGrade: _sportClimbingGrade,
              onBoulderingScaleChanged: (scale) => setState(() => _boulderingScale = scale),
              onBoulderingGradeChanged: (grade) => setState(() => _boulderingGrade = grade),
              onSportClimbingScaleChanged: (scale) => setState(() => _sportClimbingScale = scale),
              onSportClimbingGradeChanged: (grade) => setState(() => _sportClimbingGrade = grade),
              allowUnknown: false, // No "I don't know" options during onboarding
            ),
            AppSizedBox.heightLg,
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final isLastStep = _currentStep == 5;
    
    return Container(
      padding: AppEdgeInsets.lg,
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: TextButton(
                onPressed: profileState.isLoading ? null : _previousStep,
                child: const Text(AppStrings.previous),
              ),
            ),
          if (_currentStep > 0) AppSizedBox.widthMd,
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: profileState.isLoading ? null : _nextStep,
              child: profileState.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isLastStep ? AppStrings.completeOnboarding : AppStrings.next),
            ),
          ),
        ],
      ),
    );
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      if (_currentStep < 5) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        _completeOnboarding();
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _nameFormKey.currentState?.validate() ?? false;
      case 1:
        return _dobFormKey.currentState?.validate() ?? false;
      case 2:
        return true; // Gender is always valid (has default)
      case 3:
        return true; // Units toggle is always valid
      case 4:
        return _physicalStatsFormKey.currentState?.validate() ?? false;
      case 5:
        // Must select at least one climbing grade (either bouldering or sport climbing)
        final hasBoulderingGrade = _boulderingScale != null && _boulderingGrade != null;
        final hasSportClimbingGrade = _sportClimbingScale != null && _sportClimbingGrade != null;
        return hasBoulderingGrade || hasSportClimbingGrade;
      default:
        return false;
    }
  }

  Future<void> _completeOnboarding() async {
    LoggerService.info('OnboardingPage: Completing onboarding process');
    
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        LoggerService.error('OnboardingPage: No current user found');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.onboardingError),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }

      final profileState = ref.read(profileControllerProvider);
      final isMetric = profileState.isMetricUnits;

      await ref.read(profileControllerProvider.notifier).createProfile(
        userId: user.id,
        name: _name,
        dateOfBirth: _dateOfBirth!,
        gender: _gender,
        weight: _weight,
        height: _height,
        isWeightMetric: isMetric,
        isHeightMetric: isMetric,
        // Dual climbing grades
        boulderingScale: _boulderingScale,
        boulderingGrade: _boulderingGrade,
        sportClimbingScale: _sportClimbingScale,
        sportClimbingGrade: _sportClimbingGrade,
      );
      
      LoggerService.info('OnboardingPage: Profile created successfully');
    } catch (e) {
      LoggerService.error('OnboardingPage: Failed to complete onboarding - $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.onboardingError),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}