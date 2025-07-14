import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/utils/form_validators.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../controllers/profile_controller.dart';

class OnboardingStepOneWidget extends ConsumerStatefulWidget {
  final String? initialFullName;
  final DateTime? initialBirthDate;
  final Gender? initialGender;
  final double? initialHeight;
  final double? initialWeight;
  final bool isMetricUnits;
  // Climbing grades
  final String? initialBoulderingScale;
  final String? initialBoulderingGrade;
  final String? initialSportClimbingScale;
  final String? initialSportClimbingGrade;
  final VoidCallback? onContinue;
  final Function(String)? onFullNameChanged;
  final Function(DateTime?)? onBirthDateChanged;
  final Function(Gender?)? onGenderChanged;
  final Function(double?)? onHeightChanged;
  final Function(double?)? onWeightChanged;
  // Climbing grade callbacks
  final Function(String?)? onBoulderingScaleChanged;
  final Function(String?)? onBoulderingGradeChanged;
  final Function(String?)? onSportClimbingScaleChanged;
  final Function(String?)? onSportClimbingGradeChanged;

  const OnboardingStepOneWidget({
    super.key,
    this.initialFullName,
    this.initialBirthDate,
    this.initialGender,
    this.initialHeight,
    this.initialWeight,
    this.isMetricUnits = true,
    this.initialBoulderingScale,
    this.initialBoulderingGrade,
    this.initialSportClimbingScale,
    this.initialSportClimbingGrade,
    this.onContinue,
    this.onFullNameChanged,
    this.onBirthDateChanged,
    this.onGenderChanged,
    this.onHeightChanged,
    this.onWeightChanged,
    this.onBoulderingScaleChanged,
    this.onBoulderingGradeChanged,
    this.onSportClimbingScaleChanged,
    this.onSportClimbingGradeChanged,
  });

  @override
  ConsumerState<OnboardingStepOneWidget> createState() => _OnboardingStepOneWidgetState();
}

class _OnboardingStepOneWidgetState extends ConsumerState<OnboardingStepOneWidget> {
  late TextEditingController _fullNameController;
  late FocusNode _fullNameFocusNode;
  DateTime? _selectedBirthDate;
  Gender? _selectedGender;
  double? _selectedHeight;
  double? _selectedWeight;
  // Climbing grades
  String? _selectedBoulderingScale;
  String? _selectedBoulderingGrade;
  String? _selectedSportClimbingScale;
  String? _selectedSportClimbingGrade;
  
  // Modal state tracking to prevent multiple overlapping modals
  bool _isModalOpen = false;

  // Mock data for now - in real app this would come from CSV or API
  final Map<String, List<String>> _boulderingGrades = {
    'V-Scale': ['V0', 'V1', 'V2', 'V3', 'V4', 'V5', 'V6', 'V7', 'V8', 'V9', 'V10', 'V11', 'V12', 'V13', 'V14', 'V15', 'V16', 'V17'],
    'Font': ['4', '4+', '5', '5+', '6A', '6A+', '6B', '6B+', '6C', '6C+', '7A', '7A+', '7B', '7B+', '7C', '7C+', '8A', '8A+', '8B', '8B+', '8C', '8C+'],
  };

  final Map<String, List<String>> _sportClimbingGrades = {
    'YDS': ['5.5', '5.6', '5.7', '5.8', '5.9', '5.10a', '5.10b', '5.10c', '5.10d', '5.11a', '5.11b', '5.11c', '5.11d', '5.12a', '5.12b', '5.12c', '5.12d', '5.13a', '5.13b', '5.13c', '5.13d', '5.14a', '5.14b', '5.14c', '5.14d', '5.15a', '5.15b', '5.15c', '5.15d'],
    'French': ['4a', '4b', '4c', '5a', '5b', '5c', '6a', '6a+', '6b', '6b+', '6c', '6c+', '7a', '7a+', '7b', '7b+', '7c', '7c+', '8a', '8a+', '8b', '8b+', '8c', '8c+', '9a', '9a+', '9b', '9b+', '9c'],
  };

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.initialFullName ?? '');
    _fullNameFocusNode = FocusNode();
    _selectedBirthDate = widget.initialBirthDate;
    _selectedGender = widget.initialGender;
    _selectedHeight = widget.initialHeight;
    _selectedWeight = widget.initialWeight;
    // Initialize climbing grades
    _selectedBoulderingScale = widget.initialBoulderingScale;
    _selectedBoulderingGrade = widget.initialBoulderingGrade;
    _selectedSportClimbingScale = widget.initialSportClimbingScale;
    _selectedSportClimbingGrade = widget.initialSportClimbingGrade;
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
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.primaryContainer, // Auth gradient start (#282b32)
            colorScheme.secondary,        // Auth gradient end (#443e3b)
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
                          MediaQuery.of(context).padding.bottom - 48, // Account for padding
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Title
              Text(
                'Tell us about yourself!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: colorScheme.primary, // White text
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              
              // Single page - no progress indicator needed
              const SizedBox(height: 40),
              
              // Full Name Field
              _buildFullNameField(),
              const SizedBox(height: 24),
              
              // Birth Date Field
              _buildInputField(
                hint: 'birthdate',
                value: _selectedBirthDate != null 
                    ? '${_selectedBirthDate!.day}/${_selectedBirthDate!.month}/${_selectedBirthDate!.year}'
                    : null,
                onTap: () {
                  _showDatePicker(context);
                },
              ),
              const SizedBox(height: 24),
              
              // Gender Field
              _buildInputField(
                hint: 'gender',
                value: _selectedGender?.when(
                  male: () => 'Male',
                  female: () => 'Female',
                  other: () => 'Other',
                ) ?? null,
                onTap: () {
                  _showGenderPicker(context);
                },
              ),
              const SizedBox(height: 24),
              
              // Height & Weight Field
              _buildInputField(
                hint: 'height & weight',
                value: _getHeightWeightDisplay(),
                onTap: () {
                  _showHeightWeightPicker(context);
                },
              ),
              const SizedBox(height: 24),
              
              // Bouldering Field
              _buildInputField(
                hint: 'bouldering',
                value: _getBoulderingDisplay(),
                onTap: () {
                  _showBoulderingPicker(context);
                },
              ),
              const SizedBox(height: 24),
              
              // Sport Climbing Field
              _buildInputField(
                hint: 'sport',
                value: _getSportClimbingDisplay(),
                onTap: () {
                  _showSportClimbingPicker(context);
                },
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

  Widget _buildFullNameField() {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextFormField(
        controller: _fullNameController,
        focusNode: _fullNameFocusNode,
        textCapitalization: TextCapitalization.words,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: colorScheme.primary,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: 'full name',
          hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: colorScheme.primary.withOpacity(0.6),
            fontSize: 16,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
        onChanged: (value) {
          setState(() {});
          widget.onFullNameChanged?.call(value);
        },
      ),
    );
  }

  Widget _buildInputField({
    required String hint,
    String? value,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasValue = value != null && value.isNotEmpty;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          hasValue ? value! : hint,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: hasValue 
                ? colorScheme.primary 
                : colorScheme.primary.withOpacity(0.6),
            fontSize: 16,
          ),
        ),
      ),
    );
  }



  Widget _buildContinueButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isValid = _isFormValid();
    
    return Container(
      width: double.infinity,
      height: 60,
      margin: const EdgeInsets.only(bottom: 26),
      child: ElevatedButton(
        onPressed: isValid ? () => widget.onContinue?.call() : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isValid 
              ? colorScheme.secondaryContainer.withOpacity(0.5) 
              : colorScheme.surface.withOpacity(0.2),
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

  bool _isFormValid() {
    return _fullNameController.text.trim().isNotEmpty &&
           _selectedBirthDate != null &&
           _selectedGender != null &&
           _selectedHeight != null &&
           _selectedWeight != null;
  }

  Widget _buildCustomToggle(bool isMetric) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Metric label (left)
        Text(
          'metric',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.none,
          ),
        ),
        SizedBox(width: 16),
        // Toggle switch
        GestureDetector(
          onTap: () {
            ref.read(profileControllerProvider.notifier).toggleUnits();
          },
          child: Container(
            width: 50,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(14),
            ),
            child: Stack(
              children: [
                // Sliding circle
                AnimatedPositioned(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  left: isMetric ? 2 : 22,
                  top: 2,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 16),
        // Imperial label (right)
        Text(
          'imperial',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }

  String? _getBoulderingDisplay() {
    if (_selectedBoulderingScale == null || _selectedBoulderingGrade == null) return null;
    return '$_selectedBoulderingGrade ($_selectedBoulderingScale)';
  }

  String? _getSportClimbingDisplay() {
    if (_selectedSportClimbingScale == null || _selectedSportClimbingGrade == null) return null;
    return '$_selectedSportClimbingGrade ($_selectedSportClimbingScale)';
  }

  String? _getHeightWeightDisplay() {
    if (_selectedHeight == null || _selectedWeight == null) return null;
    
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    
    if (isMetric) {
      return '${_selectedHeight!.toInt()} cm, ${_selectedWeight!.toInt()} kg';
    } else {
      // Convert to imperial
      final feet = (_selectedHeight! / 30.48).floor();
      final inches = ((_selectedHeight! % 30.48) / 2.54).round();
      final lbs = (_selectedWeight! * 2.205).round();
      return '${feet}\'${inches}\", ${lbs} lbs';
    }
  }



  void _showDatePicker(BuildContext context) async {
    // Prevent multiple modals from opening
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Explicitly unfocus the full name field and any other focused fields
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    // Small delay to ensure keyboard is fully dismissed
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    final colorScheme = Theme.of(context).colorScheme;
    
    // Set default value if none selected (25 years old)
    if (_selectedBirthDate == null) {
      final defaultDate = DateTime.now().subtract(Duration(days: 365 * 25));
      setState(() {
        _selectedBirthDate = defaultDate;
      });
      widget.onBirthDateChanged?.call(defaultDate);
    }
    
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            height: 373,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF443e3b).withOpacity(0.5),
                  Color(0xFF282b32).withOpacity(0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Header with title
                Container(
                  height: 60,
                  padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                  child: Text(
                    'Select your birthdate',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                // Date picker
                Expanded(
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: _selectedBirthDate ?? DateTime.now().subtract(Duration(days: 365 * 25)),
                    maximumDate: DateTime.now().subtract(Duration(days: 365 * 13)),
                    minimumDate: DateTime.now().subtract(Duration(days: 365 * 120)),
                    onDateTimeChanged: (date) {
                      setState(() {
                        _selectedBirthDate = date;
                      });
                      widget.onBirthDateChanged?.call(date);
                    },
                  ),
                ),
                // Continue button
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'continue',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      _isModalOpen = false;
    });
    
    // After modal is dismissed, ensure focus doesn't return to text field
    if (mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }

  void _showGenderPicker(BuildContext context) async {
    // Prevent multiple modals from opening
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Explicitly unfocus the full name field and any other focused fields
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    // Small delay to ensure keyboard is fully dismissed
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    final colorScheme = Theme.of(context).colorScheme;
    
    // Set default value if none selected
    if (_selectedGender == null) {
      setState(() {
        _selectedGender = const Gender.male();
      });
      widget.onGenderChanged?.call(const Gender.male());
    }
    
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            height: 373,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF443e3b).withOpacity(0.5),
                  Color(0xFF282b32).withOpacity(0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Header with title
                Container(
                  height: 60,
                  padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                  child: Text(
                    'Select your gender',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                // Gender picker
                Expanded(
                  child: CupertinoPicker(
                    itemExtent: 44,
                    onSelectedItemChanged: (index) {
                      final genders = [
                        const Gender.male(),
                        const Gender.female(),
                        const Gender.other(),
                      ];
                      setState(() {
                        _selectedGender = genders[index];
                      });
                      widget.onGenderChanged?.call(genders[index]);
                    },
                    children: [
                      Center(child: Text('Male', style: TextStyle(color: Colors.white))),
                      Center(child: Text('Female', style: TextStyle(color: Colors.white))),
                      Center(child: Text('Other', style: TextStyle(color: Colors.white))),
                    ],
                  ),
                ),
                // Continue button
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'continue',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      _isModalOpen = false;
    });
    
    // After modal is dismissed, ensure focus doesn't return to text field
    if (mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }

  void _showHeightWeightPicker(BuildContext context) async {
    // Prevent multiple modals from opening
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Explicitly unfocus the full name field and any other focused fields
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    // Small delay to ensure keyboard is fully dismissed
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    final colorScheme = Theme.of(context).colorScheme;
    
    // Set default values if none selected
    final profileState = ref.read(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    
    if (_selectedHeight == null) {
      final defaultHeight = 100.0; // Match picker default of 100cm
      setState(() {
        _selectedHeight = defaultHeight;
      });
      widget.onHeightChanged?.call(defaultHeight);
    }
    
    if (_selectedWeight == null) {
      final defaultWeight = 30.0; // Match picker default of 30kg
      setState(() {
        _selectedWeight = defaultWeight;
      });
      widget.onWeightChanged?.call(defaultWeight);
    }
    
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final profileState = ref.watch(profileControllerProvider);
          final isMetric = profileState.isMetricUnits;
          
          return ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
              child: Container(
                height: 430,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF443e3b).withOpacity(0.5),
                      Color(0xFF282b32).withOpacity(0.5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: GradientBoxBorder(
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primary,
                        colorScheme.secondaryContainer,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    // Header with title
                    Container(
                      height: 60,
                      padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                      child: Text(
                        'Select height & weight',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    // Unit Toggle
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      child: Center(
                        child: _buildCustomToggle(isMetric),
                      ),
                    ),
                Expanded(
                  child: Row(
                    children: [
                      // Height Picker
                      Expanded(
                        child: CupertinoPicker(
                          key: ValueKey('height_picker_${isMetric ? 'metric' : 'imperial'}'),
                          itemExtent: 44,
                          onSelectedItemChanged: (index) {
                            if (isMetric) {
                              final height = 100.0 + index;
                              setState(() {
                                _selectedHeight = height;
                              });
                              widget.onHeightChanged?.call(height);
                            } else {
                              final totalInches = 48 + index; // 4'0" to 7'6"
                              final heightCm = totalInches * 2.54;
                              setState(() {
                                _selectedHeight = heightCm;
                              });
                              widget.onHeightChanged?.call(heightCm);
                            }
                          },
                          children: List.generate(
                            isMetric ? 151 : 43, // 100-250cm or 4'0" to 7'6"
                            (index) {
                              if (isMetric) {
                                return Center(child: Text('${100 + index} cm', style: TextStyle(color: Colors.white)));
                              } else {
                                final totalInches = 48 + index;
                                final feet = totalInches ~/ 12;
                                final inches = totalInches % 12;
                                return Center(child: Text('${feet}\'${inches}"', style: TextStyle(color: Colors.white)));
                              }
                            },
                          ),
                        ),
                      ),
                      // Weight Picker
                      Expanded(
                        child: CupertinoPicker(
                          key: ValueKey('weight_picker_${isMetric ? 'metric' : 'imperial'}'),
                          itemExtent: 44,
                          onSelectedItemChanged: (index) {
                            if (isMetric) {
                              final weight = 30.0 + index;
                              setState(() {
                                _selectedWeight = weight;
                              });
                              widget.onWeightChanged?.call(weight);
                            } else {
                              final weightLbs = 66 + index; // 66-661 lbs
                              final weightKg = weightLbs / 2.205;
                              setState(() {
                                _selectedWeight = weightKg;
                              });
                              widget.onWeightChanged?.call(weightKg);
                            }
                          },
                          children: List.generate(
                            isMetric ? 271 : 596, // 30-300kg or 66-661lbs
                            (index) {
                              if (isMetric) {
                                return Center(child: Text('${30 + index} kg', style: TextStyle(color: Colors.white)));
                              } else {
                                return Center(child: Text('${66 + index} lbs', style: TextStyle(color: Colors.white)));
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Continue button
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'continue',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ).then((_) {
      _isModalOpen = false;
    });
    
    // After modal is dismissed, ensure focus doesn't return to text field
    if (mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }

  void _showBoulderingPicker(BuildContext context) async {
    // Prevent multiple modals from opening
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Explicitly unfocus any focused fields
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    // Small delay to ensure keyboard is fully dismissed
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    // Set default scale and grade if none selected
    if (_selectedBoulderingScale == null) {
      final defaultGrade = _boulderingGrades['V-Scale']?.first ?? 'V0';
      setState(() {
        _selectedBoulderingScale = 'V-Scale';
        _selectedBoulderingGrade = defaultGrade;
      });
      widget.onBoulderingScaleChanged?.call('V-Scale');
      widget.onBoulderingGradeChanged?.call(defaultGrade);
    }
    
    final colorScheme = Theme.of(context).colorScheme;
    
    // Calculate initial indices for scroll controllers AFTER setting defaults
    final scales = _boulderingGrades.keys.toList();
    final initialScaleIndex = scales.indexOf(_selectedBoulderingScale!);
    
    int initialGradeIndex = 0;
    if (_selectedBoulderingScale != null && _selectedBoulderingGrade != null) {
      final grades = _boulderingGrades[_selectedBoulderingScale!] ?? [];
      initialGradeIndex = grades.indexOf(_selectedBoulderingGrade!);
      if (initialGradeIndex < 0) initialGradeIndex = 0;
    }
    
    // Create scroll controllers with initial positions
    final scaleController = FixedExtentScrollController(initialItem: initialScaleIndex >= 0 ? initialScaleIndex : 0);
    final gradeController = FixedExtentScrollController(initialItem: initialGradeIndex);
    
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          // Local variables for modal state tracking
          String? modalBoulderingScale = _selectedBoulderingScale;
          
          return ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
              child: Container(
              height: 373,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF443e3b).withOpacity(0.5),
                  Color(0xFF282b32).withOpacity(0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  height: 60,
                  padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                  child: Center(
                    child: Text(
                      'Select bouldering level',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                // Picker content
                Expanded(
                  child: Row(
                    children: [
                      // Scale picker
                      Expanded(
                        child: CupertinoPicker(
                          key: ValueKey('bouldering_scale'),
                          scrollController: scaleController,
                          itemExtent: 40,
                          onSelectedItemChanged: (index) {
                            final scales = _boulderingGrades.keys.toList();
                            final newScale = scales[index];
                            // Auto-select first grade of new scale
                            final firstGrade = _boulderingGrades[newScale]?.first;
                            setState(() {
                              _selectedBoulderingScale = newScale;
                              _selectedBoulderingGrade = firstGrade;
                            });
                            setModalState(() {
                              modalBoulderingScale = newScale;
                            });
                            widget.onBoulderingScaleChanged?.call(newScale);
                            widget.onBoulderingGradeChanged?.call(firstGrade);
                          },
                          children: _boulderingGrades.keys.map((scale) => Center(
                            child: Text(scale, style: const TextStyle(color: Colors.white)),
                          )).toList(),
                        ),
                      ),
                      // Grade picker
                      Expanded(
                        child: modalBoulderingScale != null
                          ? CupertinoPicker(
                              key: ValueKey('bouldering_grade_$modalBoulderingScale'),
                              scrollController: modalBoulderingScale == _selectedBoulderingScale ? gradeController : FixedExtentScrollController(initialItem: 0),
                              itemExtent: 40,
                              onSelectedItemChanged: (index) {
                                final grades = _boulderingGrades[modalBoulderingScale!]!;
                                setModalState(() {
                                  _selectedBoulderingGrade = grades[index];
                                });
                                setState(() {
                                  _selectedBoulderingGrade = grades[index];
                                });
                                widget.onBoulderingGradeChanged?.call(_selectedBoulderingGrade);
                              },
                              children: _boulderingGrades[modalBoulderingScale!]!.map((grade) => Center(
                                child: Text(grade, style: const TextStyle(color: Colors.white)),
                              )).toList(),
                            )
                          : const Center(
                              child: Text('Select scale first', style: TextStyle(color: Colors.white70)),
                            ),
                      ),
                    ],
                  ),
                ),
                // Continue button
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'continue',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
        },
      ),
    );
    
    // Dispose controllers
    scaleController.dispose();
    gradeController.dispose();
    
    _isModalOpen = false;
    // After modal is dismissed, ensure focus doesn't return to text field
    if (mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }

  void _showSportClimbingPicker(BuildContext context) async {
    // Prevent multiple modals from opening
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    // Explicitly unfocus any focused fields
    _fullNameFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    
    // Small delay to ensure keyboard is fully dismissed
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    // Set default scale and grade if none selected
    if (_selectedSportClimbingScale == null) {
      final defaultGrade = _sportClimbingGrades['YDS']?.first ?? '5.5';
      setState(() {
        _selectedSportClimbingScale = 'YDS';
        _selectedSportClimbingGrade = defaultGrade;
      });
      widget.onSportClimbingScaleChanged?.call('YDS');
      widget.onSportClimbingGradeChanged?.call(defaultGrade);
    }
    
    final colorScheme = Theme.of(context).colorScheme;
    
    // Calculate initial indices for scroll controllers AFTER setting defaults
    final scales = _sportClimbingGrades.keys.toList();
    final initialScaleIndex = scales.indexOf(_selectedSportClimbingScale!);
    
    int initialGradeIndex = 0;
    if (_selectedSportClimbingScale != null && _selectedSportClimbingGrade != null) {
      final grades = _sportClimbingGrades[_selectedSportClimbingScale!] ?? [];
      initialGradeIndex = grades.indexOf(_selectedSportClimbingGrade!);
      if (initialGradeIndex < 0) initialGradeIndex = 0;
    }
    
    // Create scroll controllers with initial positions
    final scaleController = FixedExtentScrollController(initialItem: initialScaleIndex >= 0 ? initialScaleIndex : 0);
    final gradeController = FixedExtentScrollController(initialItem: initialGradeIndex);
    
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          // Local variables for modal state tracking
          String? modalSportClimbingScale = _selectedSportClimbingScale;
          
          return ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            height: 373,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF443e3b).withOpacity(0.5),
                  Color(0xFF282b32).withOpacity(0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  height: 60,
                  padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                  child: Center(
                    child: Text(
                      'Select sport climbing level',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
                // Picker content
                Expanded(
                  child: Row(
                    children: [
                      // Scale picker
                      Expanded(
                        child: CupertinoPicker(
                          key: ValueKey('sport_scale'),
                          scrollController: scaleController,
                          itemExtent: 40,
                          onSelectedItemChanged: (index) {
                            final scales = _sportClimbingGrades.keys.toList();
                            final newScale = scales[index];
                            // Auto-select first grade of new scale
                            final firstGrade = _sportClimbingGrades[newScale]?.first;
                            setState(() {
                              _selectedSportClimbingScale = newScale;
                              _selectedSportClimbingGrade = firstGrade;
                            });
                            setModalState(() {
                              modalSportClimbingScale = newScale;
                            });
                            widget.onSportClimbingScaleChanged?.call(newScale);
                            widget.onSportClimbingGradeChanged?.call(firstGrade);
                          },
                          children: _sportClimbingGrades.keys.map((scale) => Center(
                            child: Text(scale, style: const TextStyle(color: Colors.white)),
                          )).toList(),
                        ),
                      ),
                      // Grade picker
                      Expanded(
                        child: modalSportClimbingScale != null
                          ? CupertinoPicker(
                              key: ValueKey('sport_grade_$modalSportClimbingScale'),
                              scrollController: modalSportClimbingScale == _selectedSportClimbingScale ? gradeController : FixedExtentScrollController(initialItem: 0),
                              itemExtent: 40,
                              onSelectedItemChanged: (index) {
                                final grades = _sportClimbingGrades[modalSportClimbingScale!]!;
                                setModalState(() {
                                  _selectedSportClimbingGrade = grades[index];
                                });
                                setState(() {
                                  _selectedSportClimbingGrade = grades[index];
                                });
                                widget.onSportClimbingGradeChanged?.call(_selectedSportClimbingGrade);
                              },
                              children: _sportClimbingGrades[modalSportClimbingScale!]!.map((grade) => Center(
                                child: Text(grade, style: const TextStyle(color: Colors.white)),
                              )).toList(),
                            )
                          : const Center(
                              child: Text('Select scale first', style: TextStyle(color: Colors.white70)),
                            ),
                      ),
                    ],
                  ),
                ),
                // Continue button
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'continue',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
          );
        },
      ),
    );
    
    // Dispose controllers
    scaleController.dispose();
    gradeController.dispose();
    
    _isModalOpen = false;
    // After modal is dismissed, ensure focus doesn't return to text field
    if (mounted) {
      FocusScope.of(context).unfocus();
      _fullNameFocusNode.unfocus();
    }
  }
} 