import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/theme_provider.dart';

class NumericInputField extends StatefulWidget {
  final int value;
  final int minValue;
  final int maxValue;
  final String? label;
  final Function(int) onChanged;
  final double fontSize;
  final bool showLabel;

  const NumericInputField({
    super.key,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.onChanged,
    this.label,
    this.fontSize = 40,
    this.showLabel = true,
  });

  @override
  State<NumericInputField> createState() => _NumericInputFieldState();
}

class _NumericInputFieldState extends State<NumericInputField> {
  late TextEditingController _controller;
  bool _isEditing = false;
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _fieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isEditing) {
        _saveValue();
      }
    });
  }

  @override
  void didUpdateWidget(NumericInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_isEditing) {
      _controller.text = widget.value.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() {
      _isEditing = true;
      _controller.text = widget.value.toString();
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });
    _focusNode.requestFocus();
    
    // Ensure the field is visible when keyboard appears, accounting for overlay buttons
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_fieldKey.currentContext != null) {
        // Position field higher up to avoid overlay buttons when they're visible
        
        Scrollable.ensureVisible(
          _fieldKey.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          // Add extra alignment to account for overlay buttons
          alignment: 0.3, // Position field higher up to avoid buttons
        );
      }
    });
  }

  void _saveValue() {
    final newValue = int.tryParse(_controller.text) ?? widget.value;
    final clampedValue = newValue.clamp(widget.minValue, widget.maxValue);
    widget.onChanged(clampedValue);
    setState(() {
      _isEditing = false;
      _controller.text = clampedValue.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: _fieldKey,
      onTap: _startEditing,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              vertical:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            ),
            decoration: BoxDecoration(
              color: _isEditing
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(
                    context, AppBorderRadius.small),
              ),
              border: _isEditing
                  ? Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.5),
                      width: 1,
                    )
                  : null,
            ),
            child: _isEditing
                ? IntrinsicWidth(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: widget.fontSize *
                                ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.w500,
                            height: 1.0,
                          ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      onSubmitted: (_) => _saveValue(),
                      onEditingComplete: _saveValue,
                    ),
                  )
                : Text(
                    widget.value.toString(),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: widget.fontSize *
                              ResponsiveUtils.responsiveFontScale(context),
                          fontWeight: FontWeight.w500,
                          height: 1.0,
                        ),
                  ),
          ),
          if (widget.showLabel && widget.label != null)
            Text(
              widget.label!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.6),
                    fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                    height: GridTypography.height10,
                  ),
            ),
        ],
      ),
    );
  }
}

class CompactNumericInputField extends StatefulWidget {
  final int value;
  final int minValue;
  final int maxValue;
  final Function(int) onChanged;

  const CompactNumericInputField({
    super.key,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.onChanged,
  });

  @override
  State<CompactNumericInputField> createState() =>
      _CompactNumericInputFieldState();
}

class _CompactNumericInputFieldState extends State<CompactNumericInputField> {
  late TextEditingController _controller;
  bool _isEditing = false;
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _fieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isEditing) {
        _saveValue();
      }
    });
  }

  @override
  void didUpdateWidget(CompactNumericInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_isEditing) {
      _controller.text = widget.value.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() {
      _isEditing = true;
      _controller.text = widget.value.toString();
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });
    _focusNode.requestFocus();
    
    // Ensure the field is visible when keyboard appears, accounting for overlay buttons
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_fieldKey.currentContext != null) {
        // Position field higher up to avoid overlay buttons when they're visible
        
        Scrollable.ensureVisible(
          _fieldKey.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          // Add extra alignment to account for overlay buttons
          alignment: 0.3, // Position field higher up to avoid buttons
        );
      }
    });
  }

  void _saveValue() {
    final newValue = int.tryParse(_controller.text) ?? widget.value;
    final clampedValue = newValue.clamp(widget.minValue, widget.maxValue);
    widget.onChanged(clampedValue);
    setState(() {
      _isEditing = false;
      _controller.text = clampedValue.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: _fieldKey,
      onTap: _startEditing,
      child: Container(
        width: ResponsiveUtils.responsiveSpacing(context, 48),
        height: ResponsiveUtils.responsiveSpacing(context, 48),
        padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, 4),
        ),
        decoration: BoxDecoration(
          color: _isEditing
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(
                context, AppBorderRadius.small),
          ),
          border: _isEditing
              ? Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.5),
                  width: 1,
                )
              : Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.2),
                  width: 1,
                ),
        ),
        alignment: Alignment.center,
        child: _isEditing
            ? TextField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize:
                          GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height16,
                      fontWeight: FontWeight.w600,
                    ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                onSubmitted: (_) => _saveValue(),
                onEditingComplete: _saveValue,
              )
            : Text(
                widget.value.toString(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize:
                          GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height16,
                      fontWeight: FontWeight.w600,
                    ),
              ),
      ),
    );
  }
}
