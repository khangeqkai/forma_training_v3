import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';

class MaxPullSessionSavePage extends ConsumerWidget {
  const MaxPullSessionSavePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    const Spacer(), // Push everything else down
                  ],
                ),
              ),
            ),
            // Bottom navigation bar positioned outside SafeArea (like main navigation)
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPadding + AppSpacing.sm,
              child: _buildBottomActionBar(context, isSmallScreen, ref),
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

  Widget _buildBottomActionBar(BuildContext context, bool isSmallScreen, WidgetRef ref) {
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
                  onTap: () => _handleSave(context, ref),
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
                  onTap: () => _handleNo(context, ref),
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

  Future<void> _handleSave(BuildContext context, WidgetRef ref) async {
    // Stop training mode and exit the flow
    await _stopTrainingMode(context, ref);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _handleNo(BuildContext context, WidgetRef ref) async {
    // Stop training mode and exit the flow
    await _stopTrainingMode(context, ref);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _stopTrainingMode(BuildContext context, WidgetRef ref) async {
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