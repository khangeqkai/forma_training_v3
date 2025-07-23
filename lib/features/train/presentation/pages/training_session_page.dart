import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../widgets/real_time_force_chart.dart';

class TrainingSessionPage extends ConsumerStatefulWidget {
  final String trainingType;
  
  const TrainingSessionPage({
    super.key,
    required this.trainingType,
  });

  @override
  ConsumerState<TrainingSessionPage> createState() => _TrainingSessionPageState();
}

class _TrainingSessionPageState extends ConsumerState<TrainingSessionPage> {
  bool _trainingStarted = false;

  @override
  void initState() {
    super.initState();
    // Start training mode for playground after widget is built
    if (widget.trainingType == 'playground') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startTrainingMode();
      });
    }
  }

  @override
  void dispose() {
    // Stop training mode when leaving the page
    if (_trainingStarted) {
      _stopTrainingMode();
    }
    super.dispose();
  }

  Future<void> _startTrainingMode() async {
    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevice = deviceState.connectedDevices.isNotEmpty 
        ? deviceState.connectedDevices.first 
        : null;
    
    if (connectedDevice != null) {
      try {
        debugPrint('Starting training mode for device: ${connectedDevice.id}');
        final trainingController = ref.read(trainingModeControllerProvider.notifier);
        await trainingController.initializeWithDevice(connectedDevice.id);
        await trainingController.startTrainingMode(connectedDevice.id);
        _trainingStarted = true;
        
        // Verify state is updated
        final trainingState = ref.read(trainingModeControllerProvider);
        debugPrint('Training mode started successfully - isActive: ${trainingState.isTrainingActive}');
      } catch (e) {
        // Handle error silently or show error message
        debugPrint('Failed to start training mode: $e');
      }
    } else {
      debugPrint('No connected device found');
    }
  }

  Future<void> _stopTrainingMode() async {
    try {
      debugPrint('Stopping training mode...');
      final trainingState = ref.read(trainingModeControllerProvider);
      debugPrint('Current training state - isActive: ${trainingState.isTrainingActive}, isStopping: ${trainingState.isStopping}');
      
      // Always try to stop, even if state says it's not active
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
      _trainingStarted = false;
      debugPrint('Training mode stopped successfully');
    } catch (e) {
      // Handle error silently
      debugPrint('Failed to stop training mode: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          // Stop training mode before allowing pop
          if (_trainingStarted) {
            await _stopTrainingMode();
          }
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: widget.trainingType == 'playground'
              ? const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF282B32), // Top color #282B32
                      Color(0xFFFF5449), // Bottom color #FF5449
                    ],
                  ),
                )
              : null,
          child: Stack(
            children: [
              // Main content
              SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.responsiveSpacing(context, 17.0),
              ),
              child: widget.trainingType == 'playground'
                  ? _buildPlaygroundContent()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 17)),
                        
                        // Header section - adjusted for back button space
                        Padding(
                          padding: EdgeInsets.only(
                            left: ResponsiveUtils.responsiveSpacing(context, 55), // Space for back button
                          ),
                          child: Text(
                            _getTrainingTitle(widget.trainingType),
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 20 * ResponsiveUtils.responsiveFontScale(context),
                              height: 1.0,
                            ),
                          ),
                        ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 40)),
                    
                    // Main content area
                    Expanded(
                      child: _buildComingSoonContent(),
                    ),
                      ],
                    ),
            ),
          ),
          // Standardized back button
          StandardizedBackButton(
            onPressed: () async {
              // Stop training mode before navigation
              if (_trainingStarted) {
                await _stopTrainingMode();
              }
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            iconColor: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildPlaygroundContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter = MobileAlignmentUtils.calculateBackButtonVisualCenter(context);
    
    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = 3.0;
    final adjustedPadding = backButtonVisualCenter + lineThickness;
    
    return Stack(
      children: [
        // Chart takes full available space
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: const RealTimeForceChart(),
        ),
        // Title overlaid on top
        Positioned(
          top: ResponsiveUtils.responsiveSpacing(context, 17),
          left: 0,
          right: 0,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, 17),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.accessibility_new,
                  color: Colors.white,
                  size: ResponsiveUtils.responsiveIconSize(context, 28),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 12)),
                Text(
                  'Playground',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: (ResponsiveUtils.isSmallMobile(context) ? 22 : 24) * ResponsiveUtils.responsiveFontScale(context),
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComingSoonContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Training type icon
          Icon(
            _getTrainingIcon(widget.trainingType),
            size: ResponsiveUtils.responsiveIconSize(context, 80),
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          
          // Training type title
          Text(
            _getTrainingTitle(widget.trainingType),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          
          // Description
          Text(
            _getTrainingDescription(widget.trainingType),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          
          // Coming soon message
          Text(
            'Training interface coming soon',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  String _getTrainingTitle(String trainingType) {
    switch (trainingType) {
      case 'playground':
        return 'Playground';
      case 'max_pull':
        return 'Max pull';
      case 'protocols':
        return 'Protocols';
      default:
        return 'Training';
    }
  }

  String _getTrainingDescription(String trainingType) {
    switch (trainingType) {
      case 'playground':
        return 'Have a muck around.';
      case 'max_pull':
        return 'Test your peak pull force.';
      case 'protocols':
        return '3 ways to improve finger density.';
      default:
        return 'Training session';
    }
  }

  IconData _getTrainingIcon(String trainingType) {
    switch (trainingType) {
      case 'playground':
        return Icons.accessibility_new;
      case 'max_pull':
        return Icons.timeline;
      case 'protocols':
        return Icons.repeat;
      default:
        return Icons.fitness_center;
    }
  }
}