import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';

class MaxPullSaveBottomActionBar extends StatelessWidget {
  final VoidCallback onSave;
  final VoidCallback onNo;
  
  const MaxPullSaveBottomActionBar({
    super.key,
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
    final buttonSpacing = isSmallScreen ? AppSpacing.navigationButtonSpacing : AppSpacing.buttonSpace;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: containerHeight,
      margin: EdgeInsets.only(left: sideSpacing, right: sideSpacing),
      child: Stack(
        children: [
          // Center section - Save button (exactly like bottom nav center button)
          Positioned(
            left: buttonSpacing,
            right: buttonSpacing,
            top: (containerHeight - buttonHeight) / 2,
            height: buttonHeight,
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Same width constraints as navigation bar center button
                  final maxWidth = constraints.maxWidth;
                  final preferredWidth = isSmallScreen ? 168.0 : 184.0;
                  final centerWidth = maxWidth > preferredWidth ? preferredWidth : maxWidth;

                  return Container(
                    width: centerWidth,
                    height: buttonHeight,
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
                  );
                },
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