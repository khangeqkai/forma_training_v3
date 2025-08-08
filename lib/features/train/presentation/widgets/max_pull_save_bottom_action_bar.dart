import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import 'sleep_countdown_back_button.dart';

class MaxPullSaveBottomActionBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onNo;
  
  const MaxPullSaveBottomActionBar({
    super.key,
    required this.onBack,
    required this.onSave,
    required this.onNo,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottomPadding + AppSpacing.sm,
      child: _buildBottomActionBar(context, isSmallScreen),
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
          // Left button - Back (with sleep countdown)
          Positioned(
            left: 0,
            top: (containerHeight - buttonHeight) / 2,
            width: buttonHeight,
            height: buttonHeight,
            child: SleepCountdownBackButton(
              onPressed: onBack,
              backgroundColor: colorScheme.surface,
              iconColor: colorScheme.onSurface,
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
                  onTap: onSave,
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
                  onTap: onNo,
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
}