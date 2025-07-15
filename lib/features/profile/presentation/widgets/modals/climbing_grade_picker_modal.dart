import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../domain/entities/climbing_grade_entity.dart';

class ClimbingGradePickerModal extends StatefulWidget {
  final ClimbingType climbingType;
  final String? initialScale;
  final String? initialGrade;
  final Map<String, List<String>> availableGrades;
  final Function(String?) onScaleChanged;
  final Function(String?) onGradeChanged;
  
  const ClimbingGradePickerModal({
    super.key,
    required this.climbingType,
    this.initialScale,
    this.initialGrade,
    required this.availableGrades,
    required this.onScaleChanged,
    required this.onGradeChanged,
  });

  @override
  State<ClimbingGradePickerModal> createState() => _ClimbingGradePickerModalState();
}

class _ClimbingGradePickerModalState extends State<ClimbingGradePickerModal> {
  late FixedExtentScrollController _scaleController;
  late FixedExtentScrollController _gradeController;
  late String? _selectedScale;
  late String? _selectedGrade;
  
  @override
  void initState() {
    super.initState();
    
    // Set default values
    _selectedScale = widget.initialScale ?? widget.availableGrades.keys.first;
    _selectedGrade = widget.initialGrade ?? widget.availableGrades[_selectedScale]?.first;
    
    // Calculate initial scroll positions
    final scales = widget.availableGrades.keys.toList();
    int scaleIndex = scales.indexOf(_selectedScale!);
    if (scaleIndex < 0) scaleIndex = 0;
    
    int gradeIndex = 0;
    if (_selectedScale != null && widget.availableGrades[_selectedScale!] != null) {
      final grades = widget.availableGrades[_selectedScale!]!;
      gradeIndex = grades.indexOf(_selectedGrade!);
      if (gradeIndex < 0) gradeIndex = 0;
    }
    
    _scaleController = FixedExtentScrollController(initialItem: scaleIndex);
    _gradeController = FixedExtentScrollController(initialItem: gradeIndex);
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _gradeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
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
                const Color(0xFF443e3b).withValues(alpha: 0.5),
                const Color(0xFF282b32).withValues(alpha: 0.5),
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
              // Header
              Container(
                height: 60,
                padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                child: Center(
                  child: Text(
                    'Select ${widget.climbingType.displayName.toLowerCase()} level',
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
                        key: ValueKey('${widget.climbingType.value}_scale'),
                        scrollController: _scaleController,
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          final scales = widget.availableGrades.keys.toList();
                          final newScale = scales[index];
                          final firstGrade = widget.availableGrades[newScale]?.first;
                          
                          setState(() {
                            _selectedScale = newScale;
                            _selectedGrade = firstGrade;
                          });
                          
                          // Update grade picker to show first grade of new scale
                          if (_gradeController.hasClients) {
                            _gradeController.animateToItem(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                          
                          widget.onScaleChanged(newScale);
                          widget.onGradeChanged(firstGrade);
                        },
                        children: widget.availableGrades.keys.map((scale) => Center(
                          child: Text(scale, style: const TextStyle(color: Colors.white)),
                        )).toList(),
                      ),
                    ),
                    // Grade picker
                    Expanded(
                      child: _selectedScale != null && widget.availableGrades[_selectedScale] != null
                        ? CupertinoPicker(
                            key: ValueKey('${widget.climbingType.value}_grade_$_selectedScale'),
                            scrollController: _gradeController,
                            itemExtent: 40,
                            onSelectedItemChanged: (index) {
                              final grades = widget.availableGrades[_selectedScale!]!;
                              final newGrade = grades[index];
                              
                              setState(() {
                                _selectedGrade = newGrade;
                              });
                              
                              widget.onGradeChanged(newGrade);
                            },
                            children: widget.availableGrades[_selectedScale!]!.map((grade) => Center(
                              child: Text(grade, style: const TextStyle(color: Colors.white)),
                            )).toList(),
                          )
                        : const Center(
                            child: Text(
                              'Select scale first',
                              style: TextStyle(color: Colors.white70),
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
  }

  /// Shows the climbing grade picker modal
}