import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import '../../../../widgets/lists_page.dart';
import '../../../../widgets/list_item_dialog.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/services/logger_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import 'profile_page.dart';
import 'device_settings_page.dart';

void _showAddDialog(BuildContext context) async {
  LoggerService.logUserAction(
    action: 'add_list_dialog_opened',
    feature: 'home',
    context: {'trigger': 'fab_pressed'},
  );
  
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return const ListItemDialog();
    },
  );
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _advancedDrawerController = AdvancedDrawerController();

  @override
  Widget build(BuildContext context) {
    return AdvancedDrawer(
      backdrop: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondaryContainer,
            ],
          ),
        ),
      ),
      controller: _advancedDrawerController,
      animationCurve: Curves.easeInOut,
      animationDuration: AppDurations.medium,
      animateChildDecoration: true,
      rtlOpening: false,
      disabledGestures: false,
      childDecoration: BoxDecoration(
        borderRadius: AppBorderRadii.extraLarge,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.3),
            blurRadius: AppSpacing.lg,
            spreadRadius: AppSpacing.xs,
            offset: const Offset(-5, 0),
          ),
        ],
      ),
      drawer: SafeArea(
        child: Container(
          padding: AppEdgeInsets.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSizedBox.heightLg,
              Text(
                'Menu',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildMenuItem(
                icon: Icons.person_outline,
                title: AppStrings.profile,
                onTap: () {
                  LoggerService.logUserAction(
                    action: 'menu_item_selected',
                    feature: 'home',
                    context: {
                      'menu_item': 'profile',
                      'navigation_target': 'ProfilePage',
                    },
                  );
                  
                  _advancedDrawerController.hideDrawer();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfilePage()),
                  );
                },
              ),
              AppSizedBox.heightLg,
              _buildMenuItem(
                icon: Icons.settings_outlined,
                title: AppStrings.deviceSettings,
                onTap: () {
                  LoggerService.logUserAction(
                    action: 'menu_item_selected',
                    feature: 'home',
                    context: {
                      'menu_item': 'device_settings',
                      'navigation_target': 'DeviceSettingsPage',
                    },
                  );
                  
                  _advancedDrawerController.hideDrawer();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DeviceSettingsPage()),
                  );
                },
              ),
              AppSizedBox.heightLg,
              _buildUnitToggleMenuItem(),
              AppSizedBox.heightLg,
              _buildMenuItem(
                icon: Icons.logout_outlined,
                title: AppStrings.signOut,
                onTap: () {
                  LoggerService.logUserAction(
                    action: 'menu_item_selected',
                    feature: 'home',
                    context: {
                      'menu_item': 'sign_out',
                      'action_type': 'dialog_trigger',
                    },
                  );
                  
                  _advancedDrawerController.hideDrawer();
                  _showSignOutDialog();
                },
              ),
              const Spacer(),
              Text(
                AppStrings.appName,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Todo Lists'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          leading: IconButton(
            onPressed: _handleMenuButtonPressed,
            icon: ValueListenableBuilder<AdvancedDrawerValue>(
              valueListenable: _advancedDrawerController,
              builder: (_, value, __) {
                return AnimatedSwitcher(
                  duration: AppDurations.fast,
                  child: Icon(
                    value.visible ? Icons.clear : Icons.menu,
                    key: ValueKey<bool>(value.visible),
                  ),
                );
              },
            ),
          ),
        ),
        body: const ListsWidget(),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _showAddDialog(context);
          },
          tooltip: 'Create List',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppBorderRadii.large,
      child: Container(
        padding: AppEdgeInsets.md,
        decoration: BoxDecoration(
          borderRadius: AppBorderRadii.large,
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              size: AppIconSizes.large,
            ),
            AppSizedBox.widthMd,
            Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitToggleMenuItem() {
    final profileState = ref.watch(profileControllerProvider);
    final isMetricUnits = profileState.isMetricUnits;
    
    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        borderRadius: AppBorderRadii.large,
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
      ),
      child: Column(
        children: [
          // Title row with icon and title
          Row(
            children: [
              Icon(
                Icons.straighten,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                size: AppIconSizes.large,
              ),
              AppSizedBox.widthMd,
              Expanded(
                child: Text(
                  AppStrings.unitSystem,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          AppSizedBox.heightSm,
          // Toggle row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.lg), // Reduced from xl + sm
                Flexible(
                  child: Text(
                    AppStrings.imperial,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: !isMetricUnits 
                          ? Theme.of(context).colorScheme.primary 
                          : Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.6),
                      fontWeight: !isMetricUnits ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs), // Reduced from sm
                Switch.adaptive(
                  value: isMetricUnits,
                  onChanged: (value) {
                    LoggerService.logUserAction(
                      action: 'unit_system_toggled',
                      feature: 'home',
                      context: {
                        'from_units': isMetricUnits ? 'metric' : 'imperial',
                        'to_units': value ? 'metric' : 'imperial',
                        'trigger_location': 'drawer_menu',
                      },
                    );
                    
                    ref.read(profileControllerProvider.notifier).toggleUnits();
                  },
                  activeThumbColor: Theme.of(context).colorScheme.primary,
                  inactiveThumbColor: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.6),
                  inactiveTrackColor: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.2),
                ),
                const SizedBox(width: AppSpacing.xs), // Reduced from sm
                Flexible(
                  child: Text(
                    AppStrings.metric,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isMetricUnits 
                          ? Theme.of(context).colorScheme.primary 
                          : Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.6),
                      fontWeight: isMetricUnits ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuButtonPressed() {
    LoggerService.logUserAction(
      action: 'drawer_opened',
      feature: 'home',
      context: {'trigger': 'menu_button_pressed'},
    );
    
    _advancedDrawerController.showDrawer();
  }

  void _showSignOutDialog() {
    LoggerService.logUserAction(
      action: 'sign_out_dialog_shown',
      feature: 'home',
      context: {'trigger': 'menu_item_selection'},
    );
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(AppStrings.signOut),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () {
                LoggerService.logUserAction(
                  action: 'sign_out_cancelled',
                  feature: 'home',
                  context: {'trigger': 'cancel_button'},
                );
                
                Navigator.of(context).pop();
              },
              child: const Text(AppStrings.cancel),
            ),
            TextButton(
              onPressed: () {
                LoggerService.logUserAction(
                  action: 'sign_out_confirmed',
                  feature: 'home',
                  context: {'trigger': 'confirm_button'},
                );
                
                Navigator.of(context).pop();
                ref.read(authControllerProvider.notifier).signOut();
              },
              child: const Text(AppStrings.signOut),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _advancedDrawerController.dispose();
    super.dispose();
  }
}