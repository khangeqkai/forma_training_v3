import 'package:flutter/material.dart';
import '../../domain/entities/navigation_state.dart';

class CustomBottomNavigation extends StatelessWidget {
  final AppTab currentTab;
  final Function(AppTab) onTabSelected;

  const CustomBottomNavigation({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Smart responsive dimensions that preserve design intent
    final isSmallScreen = screenWidth < 360;
    final circularButtonSize = isSmallScreen ? 45.0 : 50.0;
    final containerHeight = isSmallScreen ? 75.0 : 80.0;
    final sideSpacing = isSmallScreen ? 12.0 : 16.0;
    final buttonSpacing = isSmallScreen ? 50.0 : 55.0;
    
    return Container(
      height: containerHeight,
      margin: EdgeInsets.only(left: sideSpacing, right: sideSpacing, bottom: 34),
      child: Stack(
        children: [
          // Left section - circular shape
          Positioned(
            left: 0,
            top: 15,
            bottom: 15,
            width: circularButtonSize,
            child: _buildLeftSection(context, colorScheme),
          ),
          
          // Center section - with proper constraints
          Positioned(
            left: buttonSpacing,
            right: buttonSpacing,
            top: 0,
            bottom: 0,
            child: _buildCenterSection(context, colorScheme),
          ),
          
          // Right section - circular shape
          Positioned(
            right: 0,
            top: 15,
            bottom: 15,
            width: circularButtonSize,
            child: _buildRightSection(context, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftSection(BuildContext context, ColorScheme colorScheme) {
    final isSelected = currentTab == AppTab.add;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.15),
            blurRadius: 5,
            offset: const Offset(0, 5),
            spreadRadius: -1,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: () => onTabSelected(AppTab.add),
          borderRadius: BorderRadius.circular(25), // Original design value
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: isSelected 
                ? colorScheme.onSurface.withValues(alpha: 0.12) 
                : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.add,
                  key: ValueKey(isSelected),
                  size: 24,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterSection(BuildContext context, ColorScheme colorScheme) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final centerHeight = isSmallScreen ? 45.0 : 50.0;
    
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Ensure the center section doesn't exceed available space
          final maxWidth = constraints.maxWidth;
          final preferredWidth = isSmallScreen ? 170.0 : 187.0;
          final centerWidth = maxWidth > preferredWidth ? preferredWidth : maxWidth;
          
          return Container(
            width: centerWidth,
            height: centerHeight,
            decoration: ShapeDecoration(
              color: colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(35), // Original design value
              ),
              shadows: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.15),
                  blurRadius: 5,
                  offset: const Offset(0, 5),
                  spreadRadius: -1,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildNavItem(
                  context: context,
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home,
                  tab: AppTab.home,
                  colorScheme: colorScheme,
                ),
                _buildNavItem(
                  context: context,
                  icon: Icons.query_stats_outlined,
                  selectedIcon: Icons.query_stats,
                  tab: AppTab.analytics,
                  colorScheme: colorScheme,
                ),
                _buildNavItem(
                  context: context,
                  icon: Icons.people_alt_outlined,
                  selectedIcon: Icons.people_alt,
                  tab: AppTab.social,
                  colorScheme: colorScheme,
                ),
                _buildProfileItem(context, colorScheme),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRightSection(BuildContext context, ColorScheme colorScheme) {
    final isSelected = currentTab == AppTab.schedule;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.15),
            blurRadius: 5,
            offset: const Offset(0, 5),
            spreadRadius: -1,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: () => onTabSelected(AppTab.schedule),
          borderRadius: BorderRadius.circular(25), // Original design value
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: isSelected 
                ? colorScheme.onSurface.withValues(alpha: 0.12) 
                : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.calendar_month_outlined,
                  key: ValueKey(isSelected),
                  size: 24,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required IconData selectedIcon,
    required AppTab tab,
    required ColorScheme colorScheme,
  }) {
    final isSelected = currentTab == tab;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    
    // Slightly smaller containers on small screens
    final containerSize = isSmallScreen ? 32.0 : 34.0;
    final iconSize = isSmallScreen ? 24.0 : 26.0;
    final horizontalMargin = isSmallScreen ? 1.0 : 2.0;
    
    return Expanded(
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.elasticOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(horizontal: horizontalMargin, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected 
              ? colorScheme.onSurface.withValues(alpha: 0.12) 
              : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onTabSelected(tab),
              child: Container(
                width: containerSize,
                height: containerSize,
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: child,
                    );
                  },
                  child: Icon(
                    isSelected ? selectedIcon : icon,
                    key: ValueKey('${tab.name}_$isSelected'),
                    size: iconSize,
                    color: isSelected 
                      ? colorScheme.onSurface
                      : colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileItem(BuildContext context, ColorScheme colorScheme) {
    final isSelected = currentTab == AppTab.profile;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    
    // Responsive sizing for profile item
    final containerSize = isSmallScreen ? 32.0 : 34.0;
    final profileSize = isSmallScreen ? 26.0 : 28.0;
    final profileIconSize = isSmallScreen ? 14.0 : 16.0;
    final horizontalMargin = isSmallScreen ? 1.0 : 2.0;
    
    return Expanded(
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.elasticOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(horizontal: horizontalMargin, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected 
              ? colorScheme.onSurface.withValues(alpha: 0.12) 
              : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onTabSelected(AppTab.profile),
              child: Container(
                width: containerSize,
                height: containerSize,
                alignment: Alignment.center,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  width: profileSize,
                  height: profileSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: isSelected 
                      ? Border.all(color: colorScheme.onSurface, width: 2)
                      : Border.all(color: colorScheme.onSurface.withValues(alpha: 0.5), width: 1),
                    gradient: LinearGradient(
                      colors: [colorScheme.primary, colorScheme.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(
                    Icons.person,
                    size: profileIconSize,
                    color: colorScheme.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
} 