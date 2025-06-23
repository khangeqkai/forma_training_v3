import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/config/app_strings.dart';
import '../../domain/entities/climbing_grade_entity.dart';
import '../providers/profile_providers.dart';

class ClimbingGradeSelectorWidget extends ConsumerStatefulWidget {
  final ClimbingType? initialClimbingType;
  final String? initialScale;
  final String? initialGrade;
  final ValueChanged<ClimbingType?> onClimbingTypeChanged;
  final ValueChanged<String?> onScaleChanged;
  final ValueChanged<String?> onGradeChanged;
  final bool allowUnknown;

  const ClimbingGradeSelectorWidget({
    super.key,
    this.initialClimbingType,
    this.initialScale,
    this.initialGrade,
    required this.onClimbingTypeChanged,
    required this.onScaleChanged,
    required this.onGradeChanged,
    this.allowUnknown = true,
  });

  @override
  ConsumerState<ClimbingGradeSelectorWidget> createState() => _ClimbingGradeSelectorWidgetState();
}

class _ClimbingGradeSelectorWidgetState extends ConsumerState<ClimbingGradeSelectorWidget> {
  Map<ClimbingType, Map<String, List<String>>> _climbingGrades = {};
  
  // Picker controllers
  final FixedExtentScrollController _typeController = FixedExtentScrollController();
  
  // Current selections
  ClimbingType? _selectedType;
  String? _selectedScale;
  String? _selectedGrade;
  
  // Available options - will be set based on allowUnknown
  List<ClimbingType?> _climbingTypes = [];
  List<String> _availableScales = [];
  List<String> _availableGrades = [];
  
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeClimbingTypes();
    _loadClimbingGrades();
  }

  void _initializeClimbingTypes() {
    // Always use the same climbing types (no "I don't know" in left column)
    _climbingTypes = [
      const ClimbingType.bouldering(),
      const ClimbingType.sportClimbing(),
    ];
  }

  @override
  void dispose() {
    _typeController.dispose();
    super.dispose();
  }

  Future<void> _loadClimbingGrades() async {
    try {
      final repository = ref.read(climbingGradeRepositoryProvider);
      final grades = await repository.loadClimbingGrades();
      if (mounted) {
        setState(() {
          _climbingGrades = grades;
          _isLoading = false;
          
          // Initialize with provided values or default to Bouldering
          _selectedType = widget.initialClimbingType ?? const ClimbingType.bouldering();
          final typeIndex = _climbingTypes.indexOf(_selectedType);
          if (typeIndex != -1) {
            _typeController.jumpToItem(typeIndex);
          } else {
            // Default to Bouldering if type not found
            _selectedType = _climbingTypes[0]; // Bouldering
            _typeController.jumpToItem(0);
          }
          
          // Update available scales first
          _updateAvailableScales();
          
          // Then try to set the initial scale and grade
          _initializeScaleAndGrade();
        });
      }
    } catch (e) {
      LoggerService.error('ClimbingGradeSelectorWidget: Failed to load climbing grades - $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = AppStrings.failedToLoadGrades;
        });
      }
    }
  }

  void _initializeScaleAndGrade() {
    LoggerService.info('ClimbingGradeSelector: Initializing with scale: ${widget.initialScale}, grade: ${widget.initialGrade}');
    LoggerService.info('ClimbingGradeSelector: Available scales: $_availableScales');
    
    // Set the selected scale
    if (widget.initialScale != null && _availableScales.contains(widget.initialScale)) {
      _selectedScale = widget.initialScale;
      LoggerService.info('ClimbingGradeSelector: Setting scale to initial value: $_selectedScale');
    } else if (_availableScales.isNotEmpty) {
      _selectedScale = _availableScales[0];
      LoggerService.info('ClimbingGradeSelector: Setting scale to first available: $_selectedScale');
    }
    
    // Update available grades for the selected scale
    _updateAvailableGrades();
    
    LoggerService.info('ClimbingGradeSelector: Available grades: $_availableGrades');
    
    // Set the selected grade
    if (widget.initialGrade != null && _availableGrades.contains(widget.initialGrade)) {
      _selectedGrade = widget.initialGrade;
      LoggerService.info('ClimbingGradeSelector: Setting grade to initial value: $_selectedGrade');
    } else if (_availableGrades.isNotEmpty) {
      _selectedGrade = _availableGrades[0];
      LoggerService.info('ClimbingGradeSelector: Setting grade to first available: $_selectedGrade');
    }
    
    // Notify parent of current selections
    widget.onClimbingTypeChanged(_selectedType);
    widget.onScaleChanged(_selectedScale);
    widget.onGradeChanged(_selectedGrade);
  }

  void _updateAvailableScales() {
    if (_selectedType == null) {
      _availableScales = [];
      _selectedScale = null;
      _selectedGrade = null;
    } else {
      final repository = ref.read(climbingGradeRepositoryProvider);
      _availableScales = repository.getScalesForType(
        _climbingGrades, 
        _selectedType!,
        allowUnknown: widget.allowUnknown,
      );
      // If no scale is selected or current scale is invalid, auto-select first available
      if (_selectedScale == null || !_availableScales.contains(_selectedScale)) {
        if (_availableScales.isNotEmpty) {
          _selectedScale = _availableScales[0];
          LoggerService.info('ClimbingGradeSelector: Auto-selecting first scale: $_selectedScale');
        } else {
          _selectedScale = null;
        }
        _selectedGrade = null; // Reset grade when scale changes
      }
    }
    _updateAvailableGrades();
  }

  void _updateAvailableGrades() {
    if (_selectedType == null || _selectedScale == null) {
      _availableGrades = [];
      _selectedGrade = null;
    } else {
      final repository = ref.read(climbingGradeRepositoryProvider);
      _availableGrades = repository.getGradesForScale(
        _climbingGrades, 
        _selectedType!, 
        _selectedScale!,
        allowUnknown: widget.allowUnknown,
      );
      
      // If no grade is selected or current grade is invalid, auto-select first available
      if (_selectedGrade == null || !_availableGrades.contains(_selectedGrade)) {
        if (_availableGrades.isNotEmpty) {
          _selectedGrade = _availableGrades[0];
          LoggerService.info('ClimbingGradeSelector: Auto-selecting first grade: $_selectedGrade');
        } else {
          _selectedGrade = null;
        }
      }
    }
  }

  void _onTypeChanged(int index) {
    HapticFeedback.vibrate();
    setState(() {
      _selectedType = _climbingTypes[index];
      _updateAvailableScales();
    });
    widget.onClimbingTypeChanged(_selectedType);
    widget.onScaleChanged(_selectedScale);
    widget.onGradeChanged(_selectedGrade);
  }

  void _onScaleChanged(int index) {
    if (_availableScales.isEmpty) return;
    HapticFeedback.vibrate();
    setState(() {
      _selectedScale = _availableScales[index];
      _updateAvailableGrades();
    });
    widget.onScaleChanged(_selectedScale);
    widget.onGradeChanged(_selectedGrade);
  }

  void _onGradeChanged(int index) {
    if (_availableGrades.isEmpty) return;
    HapticFeedback.vibrate();
    setState(() {
      _selectedGrade = _availableGrades[index];
    });
    widget.onGradeChanged(_selectedGrade);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    if (_isLoading) {
      return Container(
        height: 250,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: AppBorderRadii.large,
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    
    if (_errorMessage != null) {
      return Container(
        height: 250,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: AppBorderRadii.large,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: colorScheme.error,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: colorScheme.error,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _loadClimbingGrades();
                },
                child: const Text(AppStrings.tryAgain),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(
        minHeight: 200,
        maxHeight: 300,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: AppBorderRadii.large,
      ),
      child: Row(
        children: [
          // Climbing Type Column
          Expanded(
            flex: 3,
            child: CupertinoPicker(
              scrollController: _typeController,
              itemExtent: 40,
              onSelectedItemChanged: _onTypeChanged,
              children: _climbingTypes.map((type) {
                return Center(
                  child: Text(
                    type!.displayName,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 16,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          
          // Divider
          Container(
            width: 1,
            height: 150,
            color: colorScheme.outline.withValues(alpha: 0.3),
          ),
          
          // Scale Column
          Expanded(
            flex: 2,
            child: _availableScales.isEmpty
                ? Center(
                    child: Text(
                      AppStrings.selectType,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  )
                : CupertinoPicker(
                    key: ValueKey('scale_${_selectedType?.value}_${_availableScales.length}'),
                    scrollController: _createScaleController(),
                    itemExtent: 40,
                    onSelectedItemChanged: _onScaleChanged,
                    children: _availableScales.map((scale) {
                      return Center(
                        child: Text(
                          scale,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 16,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
          
          // Divider
          Container(
            width: 1,
            height: 150,
            color: colorScheme.outline.withValues(alpha: 0.3),
          ),
          
          // Grade Column
          Expanded(
            flex: 2,
            child: _availableGrades.isEmpty
                ? Center(
                    child: Text(
                      AppStrings.selectScale,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  )
                : CupertinoPicker(
                    key: ValueKey('grade_${_selectedType?.value}_${_selectedScale}_${_availableGrades.length}'),
                    scrollController: _createGradeController(),
                    itemExtent: 40,
                    onSelectedItemChanged: _onGradeChanged,
                    children: _availableGrades.map((grade) {
                      return Center(
                        child: Text(
                          grade,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 16,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  FixedExtentScrollController _createScaleController() {
    int initialIndex = 0;
    if (widget.initialScale != null && _availableScales.contains(widget.initialScale)) {
      initialIndex = _availableScales.indexOf(widget.initialScale!);
      LoggerService.info('ClimbingGradeSelector: Creating scale controller with index $initialIndex for scale: ${widget.initialScale}');
    }
    return FixedExtentScrollController(initialItem: initialIndex);
  }

  FixedExtentScrollController _createGradeController() {
    int initialIndex = 0;
    if (widget.initialGrade != null && _availableGrades.contains(widget.initialGrade)) {
      initialIndex = _availableGrades.indexOf(widget.initialGrade!);
      LoggerService.info('ClimbingGradeSelector: Creating grade controller with index $initialIndex for grade: ${widget.initialGrade}');
    }
    return FixedExtentScrollController(initialItem: initialIndex);
  }
}