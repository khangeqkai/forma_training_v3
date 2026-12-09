import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/training_device_controller.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../training_devices_strings.dart';
import '../../../../core/theme/app_theme.dart';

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

  // Dialog measurements (on the 8-point grid).
  static const double _maxWidth = 416;
  static const double _minHeight = 304;
  static const double _pickerMaxWidth = 352;
  static const double _pickerMaxHeight = 504;
  static const double _colorDisplayHeight = 64;
  Color _selectedColor = DevicePalette.initial;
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
    
    return GlassDialog(
      maxWidth: _maxWidth,
      minHeight: _minHeight,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                    colorScheme.primary.withValues(alpha: AppOpacity.x20),
                    AppColors.accent.withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.add_circle_outline,
                color: colorScheme.primary,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Title
            Text(
              TrainingDevicesStrings.createNewDevice,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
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
                      TrainingDevicesStrings.deviceName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    FormFieldSurface(
                      fixedHeight: false,
                      child: TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          hintText: TrainingDevicesStrings.enterDeviceName,
                        ),
                        maxLength: 32,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Size field
                    Text(
                      TrainingDevicesStrings.sizeLabel(_currentSize.toInt()),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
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
                      TrainingDevicesStrings.color,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    
                    // Selected Color Display
                    Container(
                      width: double.infinity,
                      height: _colorDisplayHeight,
                      decoration: BoxDecoration(
                        color: _selectedColor,
                        borderRadius: BorderRadius.circular(AppBorderRadius.md),
                        border: Border.all(
                          color: colorScheme.outline.withValues(alpha: AppOpacity.x30),
                          width: 1,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _showColorPicker,
                          borderRadius: BorderRadius.circular(AppBorderRadius.md),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: AppIconSizes.lg,
                                  height: AppIconSizes.lg,
                                  decoration: BoxDecoration(
                                    color: _selectedColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colorScheme.primary,
                                      width: AppBorderWidth.thick,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colorScheme.shadow.withValues(alpha: AppOpacity.x20),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                                Expanded(
                                  child: Text(
                                    TrainingDevicesStrings.tapToChooseColor,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: _getContrastingTextColor(colorScheme, _selectedColor),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.palette_outlined,
                                  color: _getContrastingTextColor(colorScheme, _selectedColor),
                                  size: AppIconSizes.md,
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
                  color: colorScheme.errorContainer.withValues(alpha: AppOpacity.x80),
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  border: Border.all(
                    color: colorScheme.error.withValues(alpha: AppOpacity.x50),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: colorScheme.error,
                      size: AppIconSizes.md,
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
                    child: const Text(AppStrings.cancel),
                  ),
                ),
                
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
                // Create Button - Material 3 Filled Button
                Expanded(
                  child: FilledButton(
                    onPressed: _isLoading ? null : _createDevice,
                    child: _isLoading
                        ? const SizedBox(
                            width: AppIconSizes.sm,
                            height: AppIconSizes.sm,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(TrainingDevicesStrings.create),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _createDevice() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorMessage = TrainingDevicesStrings.deviceNameEmpty;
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
          _errorMessage = TrainingDevicesStrings.userNotAuthenticated;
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
          SnackBarService.showSuccess(context, TrainingDevicesStrings.deviceCreated);
        } else {
          final error = ref.read(trainingDeviceControllerProvider).error;
          setState(() {
            _errorMessage = error ?? TrainingDevicesStrings.createFailed;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = TrainingDevicesStrings.createFailedWith(e);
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
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        return GlassDialog(
          maxWidth: _pickerMaxWidth,
          maxHeight: _pickerMaxHeight,
          child: Padding(
            padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      TrainingDevicesStrings.chooseColor,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close,
                        color: colorScheme.onSurface
                            .withValues(alpha: AppOpacity.x60),
                      ),
                    ),
                  ],
                ),

                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),

                // Color Grid
                Flexible(
                  child: SingleChildScrollView(
                    child: _buildColorGrid(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildColorGrid(BuildContext context) {
    const colors = DevicePalette.colors;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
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
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              border: isSelected
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: AppBorderWidth.thick,
                    )
                  : Border.all(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x30),
                      width: 1,
                    ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.shadow.withValues(alpha: AppOpacity.x10),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: isSelected
                ? Icon(
                    Icons.check,
                    color: Theme.of(context).colorScheme.onSurface,
                    size: AppIconSizes.md,
                  )
                : null,
          ),
        );
      },
    );
  }

  Color _getContrastingTextColor(
      ColorScheme colorScheme, Color backgroundColor) {
    // Calculate luminance to determine if we should use light or dark text
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? colorScheme.onPrimary : colorScheme.primary;
  }
}
