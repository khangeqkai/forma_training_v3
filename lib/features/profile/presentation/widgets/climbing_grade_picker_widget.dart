import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/border_radius.dart';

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
    _availableScales = widget.scaleData.keys.toList();

    if (widget.allowUnknown) {
      // Add "I don't know" option first if not already present
      const unknownOption = "I don't know";
      if (!_availableScales.contains(unknownOption)) {
        _availableScales.insert(0, unknownOption);
      }
    }

    // Reset grade when scales change
    _availableGrades = [];
    _selectedGrade = null;
  }

  void _initializeScaleAndGrade() {
    // Set initial scale
    if (widget.initialScale != null &&
        _availableScales.contains(widget.initialScale)) {
      _selectedScale = widget.initialScale;
    } else if (_availableScales.isNotEmpty) {
      _selectedScale = _availableScales.first;
    }

    // Update available grades
    _updateAvailableGrades();

    // Set initial grade
    if (widget.initialGrade != null &&
        _availableGrades.contains(widget.initialGrade)) {
      _selectedGrade = widget.initialGrade;
    } else if (_availableGrades.isNotEmpty) {
      _selectedGrade = _availableGrades.first;
    }
  }

  void _updateAvailableGrades() {
    if (_selectedScale == null || _selectedScale == "I don't know") {
      _availableGrades = widget.allowUnknown ? ["I don't know"] : [];
    } else {
      _availableGrades = widget.scaleData[_selectedScale] ?? [];

      if (widget.allowUnknown) {
        // Add "I don't know" option first if not already present
        const unknownOption = "I don't know";
        if (!_availableGrades.contains(unknownOption)) {
          _availableGrades.insert(0, unknownOption);
        }
      }
    }

    // Reset selected grade if it's not in available grades
    if (_selectedGrade != null && !_availableGrades.contains(_selectedGrade)) {
      _selectedGrade =
          _availableGrades.isNotEmpty ? _availableGrades.first : null;
    }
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
    setState(() {
      _selectedScale = _availableScales[index];
      _updateAvailableGrades();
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
              fontSize: 14,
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
                        fontSize: 14,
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
                        fontSize: 14,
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
}
