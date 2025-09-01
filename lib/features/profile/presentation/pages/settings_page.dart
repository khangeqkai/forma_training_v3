import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_menu_item_widget.dart';
import '../widgets/settings_section_widget.dart';
import '../../domain/entities/settings_menu_config_entity.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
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
                    'Settings',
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
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildSettingsSections(context, ref, profileState.isMetricUnits),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Standardized back button
          const StandardizedBackButton(),
        ],
      ),
    );
  }

  List<Widget> _buildSettingsSections(BuildContext context, WidgetRef ref, bool isMetricUnits) {
    final sections = SettingsMenuConfig.getSections(context, ref, isMetricUnits);
    final widgets = <Widget>[];
    
    for (int i = 0; i < sections.length; i++) {
      final section = sections[i];
      
      widgets.add(
        SettingsSectionWidget(
          title: section.title,
          children: _buildSectionItems(context, section.items),
        ),
      );
      
      if (i < sections.length - 1) {
        widgets.add(AppSizedBox.heightLg);
      }
    }
    
    return widgets;
  }
  
  List<Widget> _buildSectionItems(BuildContext context, List<SettingsMenuItem> items) {
    final widgets = <Widget>[];
    
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      
      widgets.add(
        ProfileMenuItemWidget(
          icon: item.icon,
          title: item.title,
          subtitle: item.subtitle,
          onTap: item.onTap ?? () {},
          trailing: item.trailing,
          showTrailingIcon: item.showTrailingIcon,
        ),
      );
      
      if (i < items.length - 1) {
        widgets.add(_buildDivider(context));
      }
    }
    
    return widgets;
  }

  Widget _buildDivider(BuildContext context) {
    return Padding(
      padding: AppEdgeInsets.horizontalMd,
      child: Divider(
        height: 1,
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
      ),
    );
  }

}
