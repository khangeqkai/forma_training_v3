import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../domain/entities/session_rating_entity.dart';
import '../widgets/modals/session_rating_modal.dart';
import '../widgets/modals/device_picker_modal.dart';
import '../widgets/session_rating_form_field.dart';
import '../widgets/device_form_field.dart';
import '../widgets/notes_text_form_field.dart';
import '../widgets/weight_arrow_field.dart';

class MaxPullSessionSavePage extends ConsumerStatefulWidget {
  const MaxPullSessionSavePage({super.key});

  @override
  ConsumerState<MaxPullSessionSavePage> createState() => _MaxPullSessionSavePageState();
}

class _MaxPullSessionSavePageState extends ConsumerState<MaxPullSessionSavePage> {
  SessionRating? _selectedRating;
  TrainingDeviceEntity? _selectedDevice;
  bool _isModalOpen = false;
  late TextEditingController _notesController;
  late FocusNode _notesFocusNode;
  double? _currentWeight;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    _notesFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserDevices();
      _loadUserClimbingMetrics();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _notesFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadUserDevices() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      await ref.read(trainingDeviceControllerProvider.notifier).getUserDevices(user.id);
      // Don't auto-select - let user see hint text and choose
    }
  }

  Future<void> _loadUserClimbingMetrics() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      try {
        await ref.read(climbingMetricsControllerProvider.notifier).getClimbingMetrics(user.id);
        final metricsState = ref.read(climbingMetricsControllerProvider);
        
        if (metricsState.metrics != null) {
          setState(() {
            _currentWeight = metricsState.metrics!.weightKg;
          });
        } else {
          // Set a default weight if no metrics exist
          setState(() {
            _currentWeight = 70.0; // Default 70kg
          });
        }
      } catch (e) {
        // Set a default weight on error
        setState(() {
          _currentWeight = 70.0; // Default 70kg
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer, // Auth gradient start
              Theme.of(context).colorScheme.secondary, // Auth gradient end
            ],
          ),
        ),
        child: Stack(
          children: [
            // Main content with SafeArea containing the title (like other pages)
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),
                    // Title positioned like other pages (inside SafeArea)
                    _buildSavePageTitle(context),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
                    // All form fields grouped at the top
                    _buildFormFieldsSection(context),
                    const Spacer(), // Push bottom action bar down
                  ],
                ),
              ),
            ),
            // Bottom navigation bar positioned outside SafeArea (like main navigation)
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPadding + AppSpacing.sm,
              child: _buildBottomActionBar(context, isSmallScreen),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavePageTitle(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.save_outlined,
          color: Theme.of(context).colorScheme.onInverseSurface,
          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.titleOverlay),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
        Text(
          'Max Pull Save',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).colorScheme.onInverseSurface,
            fontWeight: FontWeight.bold,
            fontSize: (ResponsiveUtils.isSmallMobile(context) 
                ? AppFontSizes.titleOverlaySmall 
                : AppFontSizes.titleOverlayStandard) *
                ResponsiveUtils.responsiveFontScale(context),
            height: AppLineHeights.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildFormFieldsSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        children: [
          // Session rating field
          SessionRatingFormField(
            hint: 'Your session rating',
            value: _selectedRating,
            onTap: () => _showSessionRatingPicker(context),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          
          // Device field
          DeviceFormField(
            hint: 'Device',
            value: _selectedDevice,
            onTap: () => _showDevicePicker(context),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          
          // Notes field
          NotesTextFormField(
            hint: 'Notes',
            controller: _notesController,
            focusNode: _notesFocusNode,
            onChanged: (value) {
              // Force rebuild to update character counter
              setState(() {});
            },
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          
          // Weight field
          WeightArrowField(
            hint: 'Your weight',
            weight: _currentWeight,
            onDecrease: () => _adjustWeight(-1),
            onIncrease: () => _adjustWeight(1),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context, bool isSmallScreen) {
    final containerHeight = isSmallScreen ? 72.0 : 80.0;
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;
    final buttonHeight = isSmallScreen ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: containerHeight,
      margin: EdgeInsets.only(left: sideSpacing, right: sideSpacing),
      child: Stack(
        children: [
          // Left button - Back (circular like nav)
          Positioned(
            left: 0,
            top: (containerHeight - buttonHeight) / 2,
            width: buttonHeight,
            height: buttonHeight,
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _handleBackNavigation(context),
                  child: Icon(
                    Icons.arrow_back,
                    color: colorScheme.onSurface,
                    size: isSmallScreen ? 20.0 : 24.0,
                  ),
                ),
              ),
            ),
          ),
          // Center section - Save button (long like nav center)
          Positioned(
            left: buttonHeight + 16,
            right: buttonHeight + 16,
            top: (containerHeight - buttonHeight) / 2,
            height: buttonHeight,
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppBorderRadius.button),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppBorderRadius.button),
                  onTap: () => _handleSave(context),
                  child: Center(
                    child: Text(
                      'Save',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: ResponsiveUtils.responsiveFontScale(context) * (isSmallScreen ? 14 : 16),
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Right button - No (circular like nav)
          Positioned(
            right: 0,
            top: (containerHeight - buttonHeight) / 2,
            width: buttonHeight,
            height: buttonHeight,
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _handleNo(context),
                  child: Icon(
                    Icons.close,
                    color: colorScheme.onSurface,
                    size: isSmallScreen ? 20.0 : 24.0,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleBackNavigation(BuildContext context) {
    // Return to Max Pull training page without stopping the session
    Navigator.of(context).pop();
  }

  Future<void> _handleSave(BuildContext context) async {
    // Show rating dialog first if no rating selected
    if (_selectedRating == null) {
      _showSessionRatingPicker(context);
      // Return early to let user select rating, they can press Save again
      return;
    }
    
    // TODO: Save the session with rating, device, notes, and weight data
    // Rating: _selectedRating
    // Device: _selectedDevice
    // Notes: _notesController.text
    // Weight: _currentWeight
    // For now, just proceed with the original flow
    if (!context.mounted) return;
    await _stopTrainingMode(context);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _handleNo(BuildContext context) async {
    // Stop training mode and exit the flow
    await _stopTrainingMode(context);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _showSessionRatingPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _notesFocusNode.unfocus();
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    // Set default if no value exists
    if (_selectedRating == null) {
      setState(() {
        _selectedRating = const SessionRating.feltGreat();
      });
    }

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => SessionRatingModal(
        initialRating: _selectedRating,
        onRatingChanged: (rating) {
          setState(() {
            _selectedRating = rating;
          });
        },
      ),
    );

    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _notesFocusNode.unfocus();
    }
  }

  void _showDevicePicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _notesFocusNode.unfocus();
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    // Ensure devices are loaded first
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _isModalOpen = false;
      return;
    }

    // Check if devices are already loaded
    var deviceState = ref.read(trainingDeviceControllerProvider);
    if (deviceState.devices.isEmpty && !deviceState.isLoading) {
      // Load devices if not already loaded
      await ref.read(trainingDeviceControllerProvider.notifier).getUserDevices(user.id);
      deviceState = ref.read(trainingDeviceControllerProvider);
    }

    if (deviceState.devices.isEmpty) {
      _isModalOpen = false;
      // Show error or create default device
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No devices available'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => DevicePickerModal(
        initialDevice: _selectedDevice,
        devices: deviceState.devices,
        onDeviceChanged: (device) {
          setState(() {
            _selectedDevice = device;
          });
        },
      ),
    );

    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _notesFocusNode.unfocus();
    }
  }

  void _adjustWeight(int delta) async {
    // If no current weight, start with a default weight (70kg)
    final baseWeight = _currentWeight ?? 70.0;
    final newWeight = (baseWeight + delta).clamp(30.0, 200.0); // Reasonable weight limits
    
    setState(() {
      _currentWeight = newWeight;
    });
    
    // Update climbing metrics in database if they exist
    final user = ref.read(currentUserProvider);
    final metricsState = ref.read(climbingMetricsControllerProvider);
    
    if (user != null && metricsState.metrics != null) {
      try {
        await ref.read(climbingMetricsControllerProvider.notifier).updateClimbingMetrics(
          currentMetrics: metricsState.metrics!,
          weight: newWeight,
          isWeightMetric: true,
        );
      } catch (e) {
        // Handle error silently in production
      }
    }
  }

  Future<void> _stopTrainingMode(BuildContext context) async {
    if (!context.mounted) return;
    
    try {
      // Reset lifecycle flag since this is manual stop
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      lifecycleManager.resetLifecyclePauseFlag();
      
      // Stop the training mode
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
    } catch (e) {
      // Handle error silently - widget might be disposed
    }
  }
}