import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/border_radius.dart';
import '../../domain/services/climbing_grade_management_service.dart';
import '../../../../core/theme/typography.dart';

/// Widget for selecting climbing grade scale and grade for a specific climbing type
class ClimbingGradePickerWidget extends StatefulWidget {
  final Map<String, List<String>> scaleData;
  final String? initialScale;
  final String? initialGrade;
  final ValueChanged<String?> onScaleChanged;
  final ValueChanged<String?> onGradeChanged;
  final bool allowUnknown;

  const ClimbingGradePickerWidget({
    super.key,
    required this.scaleData,
    this.initialScale,
    this.initialGrade,
    required this.onScaleChanged,
    required this.onGradeChanged,
    this.allowUnknown = true,
  });

  @override
  State<ClimbingGradePickerWidget> createState() =>
      _ClimbingGradePickerWidgetState();
}

class _ClimbingGradePickerWidgetState extends State<ClimbingGradePickerWidget> {
  // Current selections
  String? _selectedScale;
  String? _selectedGrade;

  // Available options
  List<String> _availableScales = [];
  List<String> _availableGrades = [];
  
  // Business logic service
  final ClimbingGradeManagementService _gradeService = ClimbingGradeManagementService();

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void didUpdateWidget(ClimbingGradePickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scaleData != widget.scaleData) {
      _initializeData();
    }
  }

  void _initializeData() {
    _updateAvailableScales();
    _initializeScaleAndGrade();
  }

  void _updateAvailableScales() {
    _availableScales = _gradeService.processAvailableScales(
      scaleData: widget.scaleData,
      allowUnknown: widget.allowUnknown,
    );

    // Reset grade when scales change
    _availableGrades = [];
    _selectedGrade = null;
  }

  void _initializeScaleAndGrade() {
    final initResult = _gradeService.initializeClimbingGradeState(
      scaleData: widget.scaleData,
      allowUnknown: widget.allowUnknown,
      requestedInitialScale: widget.initialScale,
      requestedInitialGrade: widget.initialGrade,
    );
    
    _availableScales = initResult.availableScales;
    _selectedScale = initResult.selectedScale;
    _availableGrades = initResult.availableGrades;
    _selectedGrade = initResult.selectedGrade;
  }

  FixedExtentScrollController _createScaleController() {
    final index =
        _selectedScale != null ? _availableScales.indexOf(_selectedScale!) : 0;
    return FixedExtentScrollController(initialItem: index >= 0 ? index : 0);
  }

  FixedExtentScrollController _createGradeController() {
    final index =
        _selectedGrade != null ? _availableGrades.indexOf(_selectedGrade!) : 0;
    return FixedExtentScrollController(initialItem: index >= 0 ? index : 0);
  }

  void _onScaleChanged(int index) {
    if (_availableScales.isEmpty) return;
    HapticFeedback.lightImpact();
    
    final newScale = _availableScales[index];
    final updateResult = _gradeService.handleScaleChange(
      newScale: newScale,
      scaleData: widget.scaleData,
      allowUnknown: widget.allowUnknown,
    );
    
    setState(() {
      _selectedScale = updateResult.selectedScale;
      _selectedGrade = updateResult.selectedGrade;
      _availableGrades = updateResult.availableGrades;
    });
    
    widget.onScaleChanged(_selectedScale);
    widget.onGradeChanged(_selectedGrade);
  }

  void _onGradeChanged(int index) {
    if (_availableGrades.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _selectedGrade = _availableGrades[index];
    });
    widget.onGradeChanged(_selectedGrade);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (widget.scaleData.isEmpty) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: AppBorderRadii.large,
        ),
        child: Center(
          child: Text(
            'No climbing grades available',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: GridTypography.size14,
              height: GridTypography.height14,
            ),
          ),
        ),
      );
    }

    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: AppBorderRadii.large,
      ),
      child: Row(
        children: [
          // Scale Column
          Expanded(
            flex: 3,
            child: _availableScales.isEmpty
                ? Center(
                    child: Text(
                      'No scales available',
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: GridTypography.size14,
                        height: GridTypography.height14,
                      ),
                    ),
                  )
                : CupertinoPicker(
                    key: ValueKey(
                        'scale_${widget.scaleData.keys.join('_')}_${_availableScales.length}'),
                    scrollController: _createScaleController(),
                    itemExtent: 40,
                    onSelectedItemChanged: _onScaleChanged,
                    children: _availableScales.map((scale) {
                      return Center(
                        child: Text(
                          scale,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: GridTypography.size16,
                            height: GridTypography.height16,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),

          // Divider
          Container(
            width: 1,
            height: 80,
            color: colorScheme.outline.withValues(alpha: 0.3),
          ),

          // Grade Column
          Expanded(
            flex: 2,
            child: _availableGrades.isEmpty
                ? Center(
                    child: Text(
                      'Select scale',
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: GridTypography.size14,
                        height: GridTypography.height14,
                      ),
                    ),
                  )
                : CupertinoPicker(
                    key: ValueKey(
                        'grade_${_selectedScale}_${_availableGrades.length}'),
                    scrollController: _createGradeController(),
                    itemExtent: 40,
                    onSelectedItemChanged: _onGradeChanged,
                    children: _availableGrades.map((grade) {
                      return Center(
                        child: Text(
                          grade,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: GridTypography.size16,
                            height: GridTypography.height16,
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
}
