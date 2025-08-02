import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/theme/opacity.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../widgets/real_time_force_chart.dart';
import '../widgets/max_pull_widget.dart';
import '../widgets/hand_selection_widget.dart';
import '../widgets/training_title_overlay_widget.dart';
import '../widgets/coming_soon_content_widget.dart';
import '../utils/training_session_utils.dart';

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
  bool _hasReachedThreshold = false;

  @override
  void initState() {
    super.initState();
    // Set default hand selection for max pull mode immediately
    if (widget.trainingType == 'max_pull') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Set R as default selection for max pull mode
        ref.read(trainingModeControllerProvider.notifier).selectHand(HandSelection.right);
        _startTrainingMode();
      });
    } else if (widget.trainingType == 'playground') {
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
        await trainingController.startTrainingMode(connectedDevice.id, trainingType: widget.trainingType);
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
        body: Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final currentValue = trainingState.currentSession?.currentValue;
            
            // Check if threshold reached and update state
            if (currentValue != null && currentValue >= 0.5 && !_hasReachedThreshold) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _hasReachedThreshold = true;
                  });
                }
              });
            }
            
            return Container(
              decoration: TrainingSessionUtils.getBackgroundDecoration(
                context, 
                widget.trainingType,
              ),
              child: Stack(
                children: [
                  // Red overlay that fades out for max_pull
                  if (widget.trainingType == 'max_pull')
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeInOut,
                      opacity: _hasReachedThreshold ? 0.0 : 1.0,
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: Theme.of(context).colorScheme.inverseSurface, // FF5449 overlay
                      ),
                    ),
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
                                    TrainingStrings.titles[widget.trainingType] ?? AppStrings.training,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color:
                                              Theme.of(context).colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: AppFontSizes.lg *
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
                                  child: ComingSoonContentWidget(trainingType: widget.trainingType),
                                ),
                              ],
                            ),
                    ),
                  ),
                  // Standardized back button
                  StandardizedBackButton(
                    onPressed: _handleBackNavigation,
                    iconColor: TrainingSessionUtils.getBackButtonIconColor(context, widget.trainingType),
                  ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  Widget _buildPlaygroundContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = AppSpacing.lineThickness;
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: const RealTimeForceChart(),
        ),
        // Title overlay
        const TrainingTitleOverlayWidget(
          title: AppStrings.playgroundOverlay,
          icon: Icons.accessibility_new,
        ),
      ],
    );
  }

  Widget _buildMaxPullContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = AppSpacing.lineThickness;
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: const MaxPullWidget(),
        ),
        // Title overlay
        const TrainingTitleOverlayWidget(
          title: AppStrings.maxPull,
          icon: Icons.timeline,
        ),
        // L-R Containers positioned above KG reading - only show when KG data is available
        Consumer(
          builder: (context, ref, child) {
            if (!_hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm, // Move up by small spacing (8px) for proper gap above polygon
              left: 0,
              right: 0,
              child: const HandSelectionWidget(),
            );
          },
        ),
        // Polygon SVG icon positioned under the selected container but above KG container
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final selectedHand = trainingState.selectedHand;
            
            // Only show polygon if threshold reached AND a hand is selected
            if (!_hasReachedThreshold || selectedHand == HandSelection.none) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height
                  AppSpacing.md + // Gap between containers
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Position at bottom of L/R container
                  ResponsiveUtils.responsiveIconSize(context, AppIconSizes.polygonIndicator), // Move up by polygon height to align bottom edge
              left: 0,
              right: 0,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final containerWidth = constraints.maxWidth / 2; // Same calculation as L container
                  final iconSize = ResponsiveUtils.responsiveIconSize(context, AppIconSizes.polygonIndicator);
                  
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Row(
                      children: [
                        // L container area - show SVG only if left is selected
                        Container(
                          width: containerWidth,
                          alignment: Alignment.center,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: animation,
                                  child: child,
                                ),
                              );
                            },
                            child: selectedHand == HandSelection.left
                                ? SvgPicture.asset(
                                    'assets/Icons/Polygon_3.svg',
                                    key: const ValueKey('left_polygon'),
                                    width: iconSize,
                                    height: iconSize,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                        // R container area - show SVG only if right is selected
                        Container(
                          width: containerWidth,
                          alignment: Alignment.center,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: animation,
                                  child: child,
                                ),
                              );
                            },
                            child: selectedHand == HandSelection.right
                                ? SvgPicture.asset(
                                    'assets/Icons/Polygon_3.svg',
                                    key: const ValueKey('right_polygon'),
                                    width: iconSize,
                                    height: iconSize,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
        // Left max value positioned above L container - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final isLeftSelected = trainingState.selectedHand == HandSelection.left;
            
            if (!_hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height (to get to top of containers)
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm + // Move up by small spacing (same as container)
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Add container height to get to bottom
                  AppSpacing.xl - // Position 32px above the bottom of L-R containers
                  AppSpacing.xl + // Subtract another 32px to move text up from bottom
                  AppSpacing.sm, // Move down by 8px
              left: AppSpacing.md, // Left padding to match container
              child: Text(
                'max: ${trainingState.currentSession?.leftMaxValue.toStringAsFixed(1) ?? '0.0'} KG',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isLeftSelected ? 1.0 : AppOpacity.disabled),
                  fontSize: AppFontSizes.md * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w400,
                ),
              ),
            );
          },
        ),
        // Right max value positioned above R container - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final isRightSelected = trainingState.selectedHand == HandSelection.right;
            
            if (!_hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height (to get to top of containers)
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm + // Move up by small spacing (same as container)
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Add container height to get to bottom
                  AppSpacing.xl - // Position 32px above the bottom of L-R containers
                  AppSpacing.xl + // Subtract another 32px to move text up from bottom
                  AppSpacing.sm, // Move down by 8px
              right: AppSpacing.md, // Right padding to match container
              child: Text(
                'max: ${trainingState.currentSession?.rightMaxValue.toStringAsFixed(1) ?? '0.0'} KG',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isRightSelected ? 1.0 : AppOpacity.disabled),
                  fontSize: AppFontSizes.md * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w400,
                ),
              ),
            );
          },
        ),
        // Left effort value positioned below left max value - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final isLeftSelected = trainingState.selectedHand == HandSelection.left;
            
            if (!_hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height (to get to top of containers)
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm + // Move up by small spacing (same as container)
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Add container height to get to bottom
                  AppSpacing.xl - // Position 32px above the bottom of L-R containers  
                  AppSpacing.xl + // Subtract another 32px (same as max text base position)
                  AppSpacing.lg + // Position 24px below max text
                  AppSpacing.sm, // Move down by 8px
              left: AppSpacing.md, // Left padding to match container
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'effort: ${trainingState.currentSession?.leftEffortTotal.round() ?? 0}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isLeftSelected ? 1.0 : AppOpacity.disabled),
                      fontSize: AppFontSizes.md * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.local_fire_department,
                    size: 16 * ResponsiveUtils.responsiveFontScale(context),
                    color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isLeftSelected ? 1.0 : AppOpacity.disabled),
                  ),
                ],
              ),
            );
          },
        ),
        // Right effort value positioned below right max value - only show when threshold reached
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final isRightSelected = trainingState.selectedHand == HandSelection.right;
            
            if (!_hasReachedThreshold) {
              return const SizedBox.shrink();
            }
            
            return Positioned(
              top: (MediaQuery.of(context).size.height - 
                  MediaQuery.of(context).padding.top - 
                  MediaQuery.of(context).padding.bottom) / 3 - 
                  35 * ResponsiveUtils.responsiveFontScale(context) + // KG container vertical offset
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md) - // KG container top padding
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // L-R container height (to get to top of containers)
                  AppSpacing.md - // Gap between containers
                  AppSpacing.sm + // Move up by small spacing (same as container)
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.containerHeight) - // Add container height to get to bottom
                  AppSpacing.xl - // Position 32px above the bottom of L-R containers  
                  AppSpacing.xl + // Subtract another 32px (same as max text base position)
                  AppSpacing.lg + // Position 24px below max text
                  AppSpacing.sm, // Move down by 8px
              right: AppSpacing.md, // Right padding to match container
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.rtl, // Right-align the row content
                children: [
                  Icon(
                    Icons.local_fire_department,
                    size: 16 * ResponsiveUtils.responsiveFontScale(context),
                    color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isRightSelected ? 1.0 : AppOpacity.disabled),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'effort: ${trainingState.currentSession?.rightEffortTotal.round() ?? 0}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onInverseSurface.withValues(alpha: isRightSelected ? 1.0 : AppOpacity.disabled),
                      fontSize: AppFontSizes.md * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

}
