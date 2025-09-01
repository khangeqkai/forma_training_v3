import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/training_device_controller.dart';

class CreateDeviceDialog extends ConsumerStatefulWidget {
  final VoidCallback onUpdate;

  const CreateDeviceDialog({
    super.key,
    required this.onUpdate,
  });

  @override
  ConsumerState<CreateDeviceDialog> createState() => _CreateDeviceDialogState();
}

class _CreateDeviceDialogState extends ConsumerState<CreateDeviceDialog> {
  late TextEditingController _nameController;
  double _currentSize = 20.0; // Default size
  Color _selectedColor = const Color(0xFFE53E3E); // Default to first color (Bright Red)
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // Background blur
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5), // Dialog content blur
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 420,
                minHeight: 300,
                maxHeight: MediaQuery.of(context).size.height * 0.8, // 80% of screen height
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Device Icon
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
                        Icons.add_circle_outline,
                        color: colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Title
                    Text(
                      'Create New Device',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Scrollable Content
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name field
                            Text(
                              'Device Name',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                                fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 16) *
                                    ResponsiveUtils.responsiveFontScale(context),
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            TextField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                hintText: 'Enter device name',
                                border: OutlineInputBorder(),
                              ),
                              maxLength: 32,
                            ),
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                            
                            // Size field
                            Text(
                              'Size: ${_currentSize.toInt()}mm',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                                fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 16) *
                                    ResponsiveUtils.responsiveFontScale(context),
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            Slider(
                              value: _currentSize,
                              min: 1.0,
                              max: 150.0,
                              divisions: 149,
                              onChanged: (value) {
                                setState(() {
                                  _currentSize = value;
                                });
                              },
                            ),
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                            
                            // Color picker
                            Text(
                              'Color',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                                fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 16) *
                                    ResponsiveUtils.responsiveFontScale(context),
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            
                            // Selected Color Display
                            Container(
                              width: double.infinity,
                              height: 60,
                              decoration: BoxDecoration(
                                color: _selectedColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colorScheme.outline.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: _showColorPicker,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: _selectedColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.2),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                                        Expanded(
                                          child: Text(
                                            'Tap to choose color',
                                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                              color: _getContrastingTextColor(_selectedColor),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.palette_outlined,
                                          color: _getContrastingTextColor(_selectedColor),
                                          size: 24,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Error Message (if any)
                    if (_errorMessage != null)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                        margin: EdgeInsets.only(bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(8),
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
                                _errorMessage!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onErrorContainer,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    // Fixed Action Buttons (outside scroll area)
                    Row(
                      children: [
                        // Cancel Button - Material 3 Outlined Button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        
                        // Create Button - Material 3 Filled Button
                        Expanded(
                          child: FilledButton(
                            onPressed: _isLoading ? null : _createDevice,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Create'),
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
    );
  }

  void _createDevice() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorMessage = 'Device name cannot be empty';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null; // Clear any previous error
    });

    try {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) {
        setState(() {
          _errorMessage = 'User not authenticated';
          _isLoading = false;
        });
        return;
      }

      final success = await ref
          .read(trainingDeviceControllerProvider.notifier)
          .createDevice(
            userId: currentUser.id,
            nickname: name,
            sizeMm: _currentSize,
            color: _selectedColor,
          );

      if (mounted) {
        if (success) {
          Navigator.of(context).pop();
          widget.onUpdate();
          _showSuccessSnackBar('Device created successfully');
        } else {
          final error = ref.read(trainingDeviceControllerProvider).error;
          setState(() {
            _errorMessage = error ?? 'Failed to create device';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to create device: ${e.toString()}';
          _isLoading = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
                child: Container(
                  constraints: const BoxConstraints(
                    maxWidth: 350,
                    maxHeight: 500,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.9),
                        Theme.of(context).colorScheme.secondary.withValues(alpha: 0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: GradientBoxBorder(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                          Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Choose Color',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: Icon(
                                Icons.close,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        
                        // Color Grid
                        Flexible(
                          child: SingleChildScrollView(
                            child: _buildColorGrid(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildColorGrid(BuildContext context) {
    // Create a comprehensive color palette
    final colors = [
      // Reds
      const Color(0xFFFF6B6B), const Color(0xFFE53E3E), const Color(0xFFDC2626), const Color(0xFF991B1B),
      const Color(0xFFFC8181), const Color(0xFFFF4757), const Color(0xFFFF3838), const Color(0xFFE74C3C),
      
      // Oranges
      const Color(0xFFFF9F43), const Color(0xFFDD6B20), const Color(0xFFEA580C), const Color(0xFFC2410C),
      const Color(0xFFFFB347), const Color(0xFFFF8C42), const Color(0xFFFF7849), const Color(0xFFD97706),
      
      // Yellows  
      const Color(0xFFFFD93D), const Color(0xFFD69E2E), const Color(0xFFEAB308), const Color(0xFFA16207),
      const Color(0xFFFFE066), const Color(0xFFFFCC02), const Color(0xFFFACC15), const Color(0xFFCA8A04),
      
      // Greens
      const Color(0xFF6BCF7F), const Color(0xFF38A169), const Color(0xFF059669), const Color(0xFF047857),
      const Color(0xFF68D391), const Color(0xFF48BB78), const Color(0xFF22C55E), const Color(0xFF16A34A),
      
      // Teals
      const Color(0xFF4ECDC4), const Color(0xFF319795), const Color(0xFF0D9488), const Color(0xFF0F766E),
      const Color(0xFF81E6D9), const Color(0xFF4FD1C7), const Color(0xFF14B8A6), const Color(0xFF0891B2),
      
      // Blues
      const Color(0xFF74B9FF), const Color(0xFF3182CE), const Color(0xFF2563EB), const Color(0xFF1D4ED8),
      const Color(0xFF63B3ED), const Color(0xFF4299E1), const Color(0xFF3B82F6), const Color(0xFF1E40AF),
      
      // Purples
      const Color(0xFFA29BFE), const Color(0xFF805AD5), const Color(0xFF7C3AED), const Color(0xFF5B21B6),
      const Color(0xFF9F7AEA), const Color(0xFF8B5CF6), const Color(0xFF7C2D12), const Color(0xFF6D28D9),
      
      // Pinks
      const Color(0xFFFF7675), const Color(0xFFD53F8C), const Color(0xFFEC4899), const Color(0xBE185D),
      const Color(0xFFFBB6CE), const Color(0xFFF472B6), const Color(0xFFE879F9), const Color(0xFFC026D3),
      
      // Grays
      const Color(0xFF8395A7), const Color(0xFF57606F), const Color(0xFF2F3542), const Color(0xFF1E293B),
      const Color(0xFFA0AEC0), const Color(0xFF718096), const Color(0xFF4A5568), const Color(0xFF2D3748),
      
      // Browns
      const Color(0xFFD2B48C), const Color(0xFF8B4513), const Color(0xFF92400E), const Color(0xFF78350F),
      const Color(0xFFDEB887), const Color(0xFFCD853F), const Color(0xFFA0522D), const Color(0xFF744210),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: colors.length,
      itemBuilder: (context, index) {
        final color = colors[index];
        final isSelected = _selectedColor == color;
        
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedColor = color;
              _errorMessage = null; // Clear any error when user makes a change
            });
            Navigator.of(context).pop();
          },
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 3,
                    )
                  : Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: isSelected
                ? const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 20,
                  )
                : null,
          ),
        );
      },
    );
  }

  Color _getContrastingTextColor(Color backgroundColor) {
    // Calculate luminance to determine if we should use light or dark text
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black87 : Colors.white;
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}