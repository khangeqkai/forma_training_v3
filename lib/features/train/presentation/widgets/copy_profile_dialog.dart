import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';

class CopyProfileDialog extends ConsumerStatefulWidget {
  final String originalProfileName;
  final List<String> existingProfileNames;

  const CopyProfileDialog({
    super.key,
    required this.originalProfileName,
    this.existingProfileNames = const [],
  });

  @override
  ConsumerState<CopyProfileDialog> createState() => _CopyProfileDialogState();
}

class _CopyProfileDialogState extends ConsumerState<CopyProfileDialog> {
  final TextEditingController _nameController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController.text = 'Copy of ${widget.originalProfileName}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _validateAndCreate() {
    setState(() {
      _error = null;
    });

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = 'Profile name cannot be empty';
      });
      return;
    }

    if (name.length > 50) {
      setState(() {
        _error = 'Profile name must be 50 characters or less';
      });
      return;
    }

    // Check for duplicate names (case-insensitive)
    final isDuplicate = widget.existingProfileNames.any(
      (existingName) => existingName.trim().toLowerCase() == name.toLowerCase(),
    );

    if (isDuplicate) {
      setState(() {
        _error = 'A profile with this name already exists';
      });
      return;
    }

    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 450,
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    // Header with Copy Icon
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary.withValues(alpha: 0.2),
                            colorScheme.secondaryContainer.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.content_copy,
                        color: colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Title
                    Text(
                      'Copy Profile',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                    // Description
                    Text(
                      'Enter a name for the copied profile.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                        fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Name input field
                    TextField(
                      controller: _nameController,
                      autofocus: false,
                      maxLength: 50,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Profile Name',
                        labelStyle: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        filled: true,
                        fillColor: colorScheme.surface.withValues(alpha: 0.5),
                        counterStyle: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      onSubmitted: (_) => _validateAndCreate(),
                    ),

                    // Error display
                    if (_error != null) ...[
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colorScheme.error.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: colorScheme.error,
                              size: 20,
                            ),
                            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            Expanded(
                              child: Text(
                                _error!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onErrorContainer,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Action buttons
                    Row(
                      children: [
                        // Cancel button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),

                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                        // Create button
                        Expanded(
                          child: FilledButton(
                            onPressed: _validateAndCreate,
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                              ),
                            ),
                            child: const Text('Create'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}