import 'package:flutter/material.dart';
import '../../../../core/theme/bottom_bar_geometry.dart';
import '../../../../core/widgets/circular_icon_button.dart';
import '../../domain/entities/navigation_state.dart';
import 'train_pill_button.dart';

/// Floating three-part bar: Home, the Train pill, Analytics.
class CustomBottomNavigation extends StatelessWidget {
  final AppTab currentTab;
  final ValueChanged<AppTab> onTabSelected;

  const CustomBottomNavigation({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final geometry = BottomBarGeometry.of(context);

    return Container(
      height: geometry.height,
      margin: EdgeInsets.symmetric(horizontal: geometry.sideInset),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: geometry.buttonTop,
            width: geometry.buttonSize,
            height: geometry.buttonSize,
            child: _buildCircle(
              context,
              tab: AppTab.home,
              icon: Icons.home_outlined,
              selectedIcon: Icons.home,
            ),
          ),
          Positioned(
            left: geometry.centerInset,
            right: geometry.centerInset,
            top: geometry.buttonTop,
            height: geometry.buttonSize,
            child: TrainPillButton(
              isSelected: currentTab == AppTab.train,
              onPressed: () => onTabSelected(AppTab.train),
            ),
          ),
          Positioned(
            right: 0,
            top: geometry.buttonTop,
            width: geometry.buttonSize,
            height: geometry.buttonSize,
            child: _buildCircle(
              context,
              tab: AppTab.analytics,
              icon: Icons.query_stats_outlined,
              selectedIcon: Icons.query_stats,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircle(
    BuildContext context, {
    required AppTab tab,
    required IconData icon,
    required IconData selectedIcon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = currentTab == tab;

    return Semantics(
      button: true,
      selected: isSelected,
      label: tab.label,
      excludeSemantics: true,
      onTap: () => onTabSelected(tab),
      child: Tooltip(
        message: tab.label,
        excludeFromSemantics: true,
        child: CircularIconButton(
          icon: isSelected ? selectedIcon : icon,
          onPressed: () => onTabSelected(tab),
          isSelected: isSelected,
          iconColor:
              isSelected ? colorScheme.secondaryContainer : colorScheme.onSurface,
          backgroundColor: colorScheme.surface,
        ),
      ),
    );
  }
}
