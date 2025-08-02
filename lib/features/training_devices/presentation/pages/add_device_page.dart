import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/training_device_controller.dart';
import '../widgets/device_size_picker_widget.dart';
import '../widgets/device_nickname_input_widget.dart';
import '../widgets/device_color_picker_widget.dart';

class AddDevicePage extends ConsumerStatefulWidget {
  const AddDevicePage({super.key});

  @override
  ConsumerState<AddDevicePage> createState() => _AddDevicePageState();
}

class _AddDevicePageState extends ConsumerState<AddDevicePage> {
  final _formKey = GlobalKey<FormState>();
  
  double _selectedSize = 10.0;
  String _nickname = '';
  Color _selectedColor = Colors.blue; // Will be replaced with theme color in initState
  
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Set default color to theme primary after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _selectedColor = Theme.of(context).colorScheme.primary;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondary,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Main content
            SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
                    child: Text(
                      'Add Device',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.fontSize ??
                                    28) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                    ),
                  ),
                  // Content
                  Expanded(
                    child: SingleChildScrollView(
              padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (deviceState.error != null)
                      Container(
                        margin: EdgeInsets.only(
                          bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                        ),
                        padding: EdgeInsets.all(
                          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.error,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Theme.of(context).colorScheme.error,
                              size: ResponsiveUtils.responsiveIconSize(context, 20),
                            ),
                            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                            Expanded(
                              child: Text(
                                deviceState.error!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.error,
                                    ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                ref.read(trainingDeviceControllerProvider.notifier).clearError();
                              },
                              icon: Icon(
                                Icons.close,
                                color: Theme.of(context).colorScheme.error,
                                size: ResponsiveUtils.responsiveIconSize(context, 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    DeviceNicknameInputWidget(
                      initialValue: _nickname,
                      onChanged: (value) {
                        setState(() {
                          _nickname = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nickname is required';
                        }
                        if (value.length > 32) {
                          return 'Nickname must be 32 characters or less';
                        }
                        return null;
                      },
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    DeviceSizePickerWidget(
                      selectedSize: _selectedSize,
                      onSizeChanged: (size) {
                        setState(() {
                          _selectedSize = size;
                        });
                      },
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    DeviceColorPickerWidget(
                      selectedColor: _selectedColor,
                      onColorChanged: (color) {
                        setState(() {
                          _selectedColor = color;
                        });
                      },
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
          // Back button positioned at bottom-left  
          const StandardizedBackButton(),
          
          // Save button positioned at bottom center (like navigation bar)
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.of(context).viewPadding.bottom + AppSpacing.sm + AppSpacing.smMd, // Match StandardizedBackButton positioning
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width < 360 ? AppSpacing.navCenterWidthSmall : AppSpacing.navCenterWidthStandard,
                height: MediaQuery.of(context).size.width < 360 ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard,
                decoration: ShapeDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppBorderRadius.button),
                  ),
                  shadows: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _isSubmitting || deviceState.isLoading 
                        ? null 
                        : _handleSubmit,
                    borderRadius: BorderRadius.circular(35),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      alignment: Alignment.center,
                      child: _isSubmitting || deviceState.isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            )
                          : Text(
                              'Save',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }


  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You must be signed in to add devices',
            style: TextStyle(color: Theme.of(context).colorScheme.onError),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final success = await ref.read(trainingDeviceControllerProvider.notifier).createDevice(
        userId: currentUser.id,
        sizeMm: _selectedSize,
        nickname: _nickname,
        color: _selectedColor,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$_nickname added successfully!',
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}