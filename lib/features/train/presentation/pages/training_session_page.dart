import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../widgets/real_time_force_chart.dart';
import '../widgets/max_pull_widget.dart';
import 'dart:ui'; // Added for ImageFilter

class TrainingSessionPage extends ConsumerStatefulWidget {
  final String trainingType;

  const TrainingSessionPage({
    super.key,
    required this.trainingType,
  });

  @override
  ConsumerState<TrainingSessionPage> createState() =>
      _TrainingSessionPageState();
}

class _TrainingSessionPageState extends ConsumerState<TrainingSessionPage> {
  bool _trainingStarted = false;

  @override
  void initState() {
    super.initState();
    // Start training mode for playground and max_pull after widget is built
    if (widget.trainingType == 'playground' || widget.trainingType == 'max_pull') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startTrainingMode();
      });
    }
  }

  @override
  void dispose() {
    // Stop training mode when leaving the page
    if (_trainingStarted) {
      // Reset lifecycle flag since this is manual stop
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      lifecycleManager.resetLifecyclePauseFlag();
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
        final trainingController =
            ref.read(trainingModeControllerProvider.notifier);
        await trainingController.initializeWithDevice(connectedDevice.id);
        await trainingController.startTrainingMode(connectedDevice.id);
        _trainingStarted = true;
      } catch (e) {
        // Handle error silently
      }
    }
  }

  Future<void> _stopTrainingMode() async {
    try {
      // Always try to stop, even if state says it's not active
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
      _trainingStarted = false;
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _handleBackNavigation() async {
    // Stop training mode before allowing pop
    if (_trainingStarted) {
      // Reset lifecycle flag since this is manual stop
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      lifecycleManager.resetLifecyclePauseFlag();
      await _stopTrainingMode();
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch training state for reactive UI updates (currently used for future enhancements)
    ref.watch(trainingModeControllerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _handleBackNavigation();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: _getBackgroundDecoration(),
          child: Stack(
            children: [
              // Main content
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                  ),
                  child: widget.trainingType == 'playground'
                      ? _buildPlaygroundContent()
                      : widget.trainingType == 'max_pull'
                      ? _buildMaxPullContent()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                                height: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.pageContent)),

                            // Header section - adjusted for back button space
                            Padding(
                              padding: EdgeInsets.only(
                                left: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.buttonSpace), // Space for back button
                              ),
                              child: Text(
                                _getTrainingTitle(widget.trainingType),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20 *
                                          ResponsiveUtils.responsiveFontScale(
                                              context),
                                      height: 1.0,
                                    ),
                              ),
                            ),

                            SizedBox(
                                height: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.chartBaseline)),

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
                onPressed: _handleBackNavigation,
                iconColor: (widget.trainingType == 'playground' || widget.trainingType == 'max_pull')
                    ? Theme.of(context).colorScheme.onInverseSurface
                    : Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaygroundContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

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
          top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
          left: 0,
          right: 0,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.accessibility_new,
                  color: Theme.of(context).colorScheme.onInverseSurface,
                  size: ResponsiveUtils.responsiveIconSize(context, 28),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                Text(
                  AppStrings.playgroundOverlay,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                        fontWeight: FontWeight.bold,
                        fontSize:
                            (ResponsiveUtils.isSmallMobile(context) ? 22 : 24) *
                                ResponsiveUtils.responsiveFontScale(context),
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

  Widget _buildMaxPullContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = 3.0;
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: const MaxPullWidget(),
        ),
        // Title overlaid on top
        Positioned(
          top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
          left: 0,
          right: 0,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.timeline,
                  color: Theme.of(context).colorScheme.onInverseSurface,
                  size: ResponsiveUtils.responsiveIconSize(context, 28),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                Text(
                  AppStrings.maxPull,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                        fontWeight: FontWeight.bold,
                        fontSize:
                            (ResponsiveUtils.isSmallMobile(context) ? 22 : 24) *
                                ResponsiveUtils.responsiveFontScale(context),
                        height: 1.0,
                      ),
                ),
              ],
            ),
          ),
        ),
        // L-R Containers positioned above KG reading
        Positioned(
          top: (MediaQuery.of(context).size.height - 
              MediaQuery.of(context).padding.top - 
              MediaQuery.of(context).padding.bottom) / 3 - 
              35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
              ResponsiveUtils.responsiveSpacing(context, 16.0) - // KG container top padding
              ResponsiveUtils.responsiveSpacing(context, 178.0) - // L-R container height
              16, // 16px gap between containers
          left: 0,
          right: 0,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Calculate half width of the available space (matching KG container)
              final containerWidth = constraints.maxWidth / 2;
              final containerHeight = ResponsiveUtils.responsiveSpacing(context, 178.0);
              
              return Row(
                children: [
                  // Left Container (L) - Half width of KG container
                  Container(
                    width: containerWidth,
                    height: containerHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.0),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.maxPullGradient.withValues(alpha: 0.0),
                          AppColors.maxPullGradient.withValues(alpha: 0.15),
                          AppColors.maxPullGradient.withValues(alpha: 0.33),
                        ],
                        stops: const [0.0, 0.48, 1.0],
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.0),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          padding: const EdgeInsets.only(left: 16.0, top: 8.0),
                          alignment: Alignment.topLeft,
                          child: Text(
                            'L',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onInverseSurface,
                              fontSize: 50 * ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // Right Container (R) - Half width of KG container
                  Container(
                    width: containerWidth,
                    height: containerHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.0),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.maxPullGradient.withValues(alpha: 0.0),
                          AppColors.maxPullGradient.withValues(alpha: 0.15),
                          AppColors.maxPullGradient.withValues(alpha: 0.33),
                        ],
                        stops: const [0.0, 0.48, 1.0],
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.0),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.0),
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          padding: const EdgeInsets.only(right: 16.0, top: 8.0),
                          alignment: Alignment.topRight,
                          child: Text(
                            'R',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onInverseSurface,
                              fontSize: 50 * ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        // Polygon SVG icon positioned in the middle of the gap between L container and KG container
        Positioned(
          top: (MediaQuery.of(context).size.height - 
              MediaQuery.of(context).padding.top - 
              MediaQuery.of(context).padding.bottom) / 3 - 
              35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
              ResponsiveUtils.responsiveSpacing(context, 16.0) - // KG container top padding
              ResponsiveUtils.responsiveSpacing(context, 178.0) - // L-R container height (same as L-R containers)
              16 + // 16px gap between containers (same as L-R containers)
              ResponsiveUtils.responsiveSpacing(context, 178.0) + // Add container height to move below L container
              -2, // Move up 2px from the bottom of L container
          left: 0,
          right: 0,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final containerWidth = constraints.maxWidth / 2; // Same calculation as L container
              final iconSize = ResponsiveUtils.responsiveIconSize(context, 14);
              
              return Row(
                children: [
                  // L container area - center the SVG within this area
                  Container(
                    width: containerWidth,
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      'assets/Icons/Polygon_3.svg',
                      width: iconSize,
                      height: iconSize,
                    ),
                  ),
                  // R container area - empty space
                  Container(
                    width: containerWidth,
                  ),
                ],
              );
            },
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
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

          // Training type title
          Text(
            _getTrainingTitle(widget.trainingType),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Description
          Text(
            _getTrainingDescription(widget.trainingType),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.8),
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

          // Coming soon message
          Text(
            AppStrings.comingSoon,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.6),
                ),
          ),
        ],
      ),
    );
  }

  String _getTrainingTitle(String trainingType) {
    return TrainingStrings.titles[trainingType] ?? AppStrings.training;
  }

  String _getTrainingDescription(String trainingType) {
    return TrainingStrings.descriptions[trainingType] ?? AppStrings.trainingSessionDescription;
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

  BoxDecoration? _getBackgroundDecoration() {
    switch (widget.trainingType) {
      case 'playground':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.inversePrimary, // Playground gradient start
              Theme.of(context).colorScheme.inverseSurface, // Playground gradient end
            ],
          ),
        );
      case 'max_pull':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.inversePrimary, // Gradient start
              Theme.of(context).colorScheme.inverseSurface, // Gradient end
            ],
          ),
        );
      default:
        return null;
    }
  }
}
