import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../domain/entities/climbing_grade_entity.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/theme/spacing.dart';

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
  State<ClimbingGradePickerModal> createState() =>
      _ClimbingGradePickerModalState();
}

class _ClimbingGradePickerModalState extends State<ClimbingGradePickerModal> {
  late FixedExtentScrollController _scaleController;
  late FixedExtentScrollController _gradeController;
  late String? _selectedScale;
  late String? _selectedGrade;

  @override
  void initState() {
    super.initState();

    // Set default values. Guard against empty data: callers should not open the
    // modal with an empty map, but never throw here if they do — fall back to
    // null selections (the build() handles a null scale/grade gracefully).
    final scales = widget.availableGrades.keys.toList();
    _selectedScale =
        widget.initialScale ?? (scales.isNotEmpty ? scales.first : null);

    final gradesForScale = _selectedScale == null
        ? const <String>[]
        : (widget.availableGrades[_selectedScale] ?? const <String>[]);
    _selectedGrade = widget.initialGrade ??
        (gradesForScale.isNotEmpty ? gradesForScale.first : null);

    // Calculate initial scroll positions
    int scaleIndex =
        _selectedScale == null ? 0 : scales.indexOf(_selectedScale!);
    if (scaleIndex < 0) scaleIndex = 0;

    int gradeIndex =
        _selectedGrade == null ? 0 : gradesForScale.indexOf(_selectedGrade!);
    if (gradeIndex < 0) gradeIndex = 0;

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
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final bottomPadding = mediaQuery.padding.bottom;
    final topPadding = mediaQuery.padding.top;

    // Calculate modal height dynamically - ensure it doesn't exceed screen bounds
    // Leave space for: top safe area + some margin + bottom safe area + margin
    final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
    final modalHeight = (373 + bottomPadding).clamp(300.0, maxModalHeight);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            height: modalHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colorScheme.surface.withValues(alpha: 0.5),
                  colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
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
                  height: ResponsiveUtils.responsiveSpacing(context, 60),
                  padding: EdgeInsets.only(
                    top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                  ),
                  child: Center(
                    child: Text(
                      'Select ${widget.climbingType.displayName.toLowerCase()} level',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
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
                            final firstGrade =
                                widget.availableGrades[newScale]?.first;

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
                          children: widget.availableGrades.keys
                              .map((scale) => Center(
                                    child: Text(scale,
                                        style: TextStyle(
                                            color: colorScheme.onSurface)),
                                  ))
                              .toList(),
                        ),
                      ),
                      // Grade picker
                      Expanded(
                        child: _selectedScale != null &&
                                widget.availableGrades[_selectedScale] != null
                            ? CupertinoPicker(
                                key: ValueKey(
                                    '${widget.climbingType.value}_grade_$_selectedScale'),
                                scrollController: _gradeController,
                                itemExtent: 40,
                                onSelectedItemChanged: (index) {
                                  final grades =
                                      widget.availableGrades[_selectedScale!]!;
                                  final newGrade = grades[index];

                                  setState(() {
                                    _selectedGrade = newGrade;
                                  });

                                  widget.onGradeChanged(newGrade);
                                },
                                children:
                                    widget.availableGrades[_selectedScale!]!
                                        .map((grade) => Center(
                                              child: Text(grade,
                                                  style: TextStyle(
                                                      color: colorScheme.onSurface)),
                                            ))
                                        .toList(),
                              )
                            : Center(
                                child: Text(
                                  'Select scale first',
                                  style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.7)),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                // Continue button
                Container(
                  height: ResponsiveUtils.responsiveSpacing(context, 60),
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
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
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                  fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 15) *
                                      ResponsiveUtils.responsiveFontScale(context),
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
    );
  }

  /// Shows the climbing grade picker modal
}
