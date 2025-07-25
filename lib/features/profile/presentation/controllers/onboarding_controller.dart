import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/services/validation_service.dart';
import '../../domain/entities/climbing_grade_entity.dart';
import '../../domain/usecases/get_climbing_grades_usecase.dart';
import '../../domain/usecases/check_username_availability_usecase.dart';
import '../providers/profile_providers.dart';

part 'onboarding_controller.freezed.dart';
part 'onboarding_controller.g.dart';

@freezed
class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default('') String fullName,
    @Default('') String username,
    DateTime? birthDate,
    Gender? gender,
    double? height,
    double? weight,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
    @Default(false) bool isLoading,
    String? error,
    @Default(true) bool isMetric,
    Map<ClimbingType, Map<String, List<String>>>? climbingGrades,
    @Default(false) bool isFormValid,
    @Default(false) bool isCheckingUsername,
    @Default(true) bool isUsernameAvailable,
    String? usernameError,
  }) = _OnboardingState;

  const OnboardingState._();

  /// Gets display text for height and weight
  String? getHeightWeightDisplay() {
    if (height == null || weight == null) return null;

    if (isMetric) {
      return '${height!.toInt()} cm, ${weight!.toInt()} kg';
    } else {
      // Convert to imperial
      final feet = (height! / 30.48).floor();
      final inches = ((height! % 30.48) / 2.54).round();
      final lbs = (weight! * 2.205).round();
      return '$feet\'$inches", $lbs lbs';
    }
  }

  /// Gets display text for bouldering grade
  String? getBoulderingDisplay() {
    if (boulderingScale == null || boulderingGrade == null) return null;
    return '$boulderingGrade ($boulderingScale)';
  }

  /// Gets display text for sport climbing grade
  String? getSportClimbingDisplay() {
    if (sportClimbingScale == null || sportClimbingGrade == null) return null;
    return '$sportClimbingGrade ($sportClimbingScale)';
  }

  /// Gets display text for gender
  String? getGenderDisplay() {
    return gender?.when(
      male: () => 'Male',
      female: () => 'Female',
      other: () => 'Other',
    );
  }

  /// Gets display text for birth date
  String? getBirthDateDisplay() {
    if (birthDate == null) return null;
    return '${birthDate!.day}/${birthDate!.month}/${birthDate!.year}';
  }
}

@riverpod
class OnboardingController extends _$OnboardingController {
  @override
  OnboardingState build() {
    return const OnboardingState();
  }

  /// Loads climbing grades data
  Future<void> loadClimbingGrades() async {
    final useCase =
        GetClimbingGradesUseCase(ref.read(climbingGradeRepositoryProvider));

    try {
      final grades = await useCase.call();
      state = state.copyWith(climbingGrades: grades);
    } catch (e) {
      state = state.copyWith(error: 'Failed to load climbing grades');
    }
  }

  /// Updates full name and validates form
  void updateFullName(String name) {
    state = state.copyWith(
      fullName: name,
      isFormValid: _validateForm(state.copyWith(fullName: name)),
    );
  }

  /// Updates username and validates form
  void updateUsername(String username) {
    final trimmedUsername = username.trim();
    
    state = state.copyWith(
      username: trimmedUsername,
      usernameError: ValidationService.validateUsername(trimmedUsername),
    );
    
    // Debounce username availability check
    _checkUsernameAvailability(trimmedUsername);
    
    // Update form validity
    state = state.copyWith(
      isFormValid: _validateForm(state),
    );
  }
  
  /// Timer for debouncing username checks
  Timer? _usernameCheckTimer;
  
  /// Checks username availability with debouncing
  Future<void> _checkUsernameAvailability(String username) async {
    // Cancel previous timer
    _usernameCheckTimer?.cancel();
    
    // Don't check if username is invalid
    final validationError = ValidationService.validateUsername(username);
    if (validationError != null) {
      state = state.copyWith(
        isUsernameAvailable: false,
        isCheckingUsername: false,
      );
      return;
    }
    
    // Set checking state
    state = state.copyWith(isCheckingUsername: true);
    
    // Debounce for 500ms
    _usernameCheckTimer = Timer(const Duration(milliseconds: 500), () async {
      final useCase = CheckUsernameAvailabilityUseCase(
        ref.read(profileRepositoryProvider),
      );
      
      final result = await useCase.call(username);
      
      // Only update if the username hasn't changed
      if (state.username == username) {
        result.fold(
          (failure) {
            state = state.copyWith(
              isCheckingUsername: false,
              isUsernameAvailable: false,
              usernameError: failure.message,
            );
          },
          (isAvailable) {
            state = state.copyWith(
              isCheckingUsername: false,
              isUsernameAvailable: isAvailable,
              usernameError: isAvailable ? null : 'Username is already taken',
            );
          },
        );
        
        // Update form validity
        state = state.copyWith(
          isFormValid: _validateForm(state),
        );
      }
    });
  }

  /// Updates birth date and validates form
  void updateBirthDate(DateTime? date) {
    state = state.copyWith(
      birthDate: date,
      isFormValid: _validateForm(state.copyWith(birthDate: date)),
    );
  }

  /// Updates gender and validates form
  void updateGender(Gender? gender) {
    state = state.copyWith(
      gender: gender,
      isFormValid: _validateForm(state.copyWith(gender: gender)),
    );
  }

  /// Updates height and validates form
  void updateHeight(double? height) {
    state = state.copyWith(
      height: height,
      isFormValid: _validateForm(state.copyWith(height: height)),
    );
  }

  /// Updates weight and validates form
  void updateWeight(double? weight) {
    state = state.copyWith(
      weight: weight,
      isFormValid: _validateForm(state.copyWith(weight: weight)),
    );
  }

  /// Updates bouldering scale and resets grade
  void updateBoulderingScale(String? scale) {
    state = state.copyWith(
      boulderingScale: scale,
      boulderingGrade: null, // Reset grade when scale changes
      isFormValid: _validateForm(state.copyWith(
        boulderingScale: scale,
        boulderingGrade: null,
      )),
    );
  }

  /// Updates bouldering grade
  void updateBoulderingGrade(String? grade) {
    state = state.copyWith(
      boulderingGrade: grade,
      isFormValid: _validateForm(state.copyWith(boulderingGrade: grade)),
    );
  }

  /// Updates sport climbing scale and resets grade
  void updateSportClimbingScale(String? scale) {
    state = state.copyWith(
      sportClimbingScale: scale,
      sportClimbingGrade: null, // Reset grade when scale changes
      isFormValid: _validateForm(state.copyWith(
        sportClimbingScale: scale,
        sportClimbingGrade: null,
      )),
    );
  }

  /// Updates sport climbing grade
  void updateSportClimbingGrade(String? grade) {
    state = state.copyWith(
      sportClimbingGrade: grade,
      isFormValid: _validateForm(state.copyWith(sportClimbingGrade: grade)),
    );
  }

  /// Toggles between metric and imperial units
  void toggleUnits() {
    state = state.copyWith(isMetric: !state.isMetric);
  }

  /// Sets loading state
  void setLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }

  /// Sets error state
  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  /// Clears error state
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Gets available scales for a climbing type
  List<String> getScalesForType(ClimbingType type) {
    if (state.climbingGrades == null) return [];

    final useCase =
        GetClimbingGradesUseCase(ref.read(climbingGradeRepositoryProvider));
    return useCase.getScalesForType(state.climbingGrades!, type,
        allowUnknown: false);
  }

  /// Gets available grades for a climbing type and scale
  List<String> getGradesForScale(ClimbingType type, String scale) {
    if (state.climbingGrades == null) return [];

    final useCase =
        GetClimbingGradesUseCase(ref.read(climbingGradeRepositoryProvider));
    return useCase.getGradesForScale(state.climbingGrades!, type, scale,
        allowUnknown: false);
  }

  /// Validates the entire form
  bool _validateForm(OnboardingState formState) {
    print('🐛 [VALIDATION] Checking form validity...');
    print('🐛 [VALIDATION] Username available: ${formState.isUsernameAvailable}');
    print('🐛 [VALIDATION] Username checking: ${formState.isCheckingUsername}');
    print('🐛 [VALIDATION] Username error: ${formState.usernameError}');
    print('🐛 [VALIDATION] Full name: "${formState.fullName}"');
    print('🐛 [VALIDATION] Username: "${formState.username}"');
    print('🐛 [VALIDATION] Birth date: ${formState.birthDate}');
    print('🐛 [VALIDATION] Gender: ${formState.gender}');
    print('🐛 [VALIDATION] Height: ${formState.height}');
    print('🐛 [VALIDATION] Weight: ${formState.weight}');
    
    // Check username availability
    if (!formState.isUsernameAvailable || 
        formState.isCheckingUsername || 
        formState.usernameError != null) {
      print('🐛 [VALIDATION] Failed username check');
      return false;
    }
    
    final isValid = ValidationService.isOnboardingFormValid(
      fullName: formState.fullName.isEmpty ? null : formState.fullName,
      username: formState.username.isEmpty ? null : formState.username,
      birthDate: formState.birthDate,
      gender: formState.gender,
      height: formState.height,
      weight: formState.weight,
      boulderingScale: formState.boulderingScale,
      boulderingGrade: formState.boulderingGrade,
      sportClimbingScale: formState.sportClimbingScale,
      sportClimbingGrade: formState.sportClimbingGrade,
      isMetric: formState.isMetric,
    );
    
    print('🐛 [VALIDATION] Form valid: $isValid');
    return isValid;
  }

  /// Validates individual fields
  String? validateFullName() {
    return ValidationService.validateFullName(
      state.fullName.isEmpty ? null : state.fullName,
    );
  }

  String? validateUsername() {
    // Return custom error if checking or if not available
    if (state.isCheckingUsername) {
      return 'Checking availability...';
    }
    if (state.usernameError != null) {
      return state.usernameError;
    }
    return ValidationService.validateUsername(
      state.username.isEmpty ? null : state.username,
    );
  }

  String? validateBirthDate() {
    return ValidationService.validateBirthDate(state.birthDate);
  }

  String? validateGender() {
    return ValidationService.validateGender(state.gender);
  }

  String? validateHeight() {
    return ValidationService.validateHeight(state.height,
        isMetric: state.isMetric);
  }

  String? validateWeight() {
    return ValidationService.validateWeight(state.weight,
        isMetric: state.isMetric);
  }
}
