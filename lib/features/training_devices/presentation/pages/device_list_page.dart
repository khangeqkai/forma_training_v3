import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../core/widgets/circular_icon_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/training_device_controller.dart';
import '../widgets/device_list_item_widget.dart';
import 'add_device_page.dart';

class DeviceListPage extends ConsumerStatefulWidget {
  const DeviceListPage({super.key});

  @override
  ConsumerState<DeviceListPage> createState() => _DeviceListPageState();
}

class _DeviceListPageState extends ConsumerState<DeviceListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDevices();
    });
  }

  void _loadDevices() {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser != null) {
      ref.read(trainingDeviceControllerProvider.notifier).getUserDevices(currentUser.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondary,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Main content
            SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.md)),
                  child: Center(
                    child: Text(
                      'My Devices',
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
                ),
                // Content with container padding (like MainNavigationPage)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: (MediaQuery.of(context).size.width < 360 ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard) + 
                             MediaQuery.of(context).viewPadding.bottom,
                    ),
                    child: _buildContent(context, deviceState, currentUser),
                  ),
                ),
              ],
            ),
          ),
            // Back button positioned at bottom-left
            const StandardizedBackButton(),
            
            // Add Device button positioned at bottom-right (matching schedule button position)
            Positioned(
              right: MediaQuery.of(context).size.width < 360 ? AppSpacing.smMd : AppSpacing.md, // Match sideSpacing
              bottom: MediaQuery.of(context).viewPadding.bottom + AppSpacing.sm + AppSpacing.smMd, // Match StandardizedBackButton exactly
              child: CircularIconButton(
                icon: Icons.add,
                onPressed: _navigateToAddDevice,
                iconColor: Theme.of(context).colorScheme.onSurface,
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, TrainingDeviceState deviceState, currentUser) {
    if (currentUser == null) {
      return _buildNotSignedInWidget();
    }

    if (deviceState.isLoading && deviceState.devices.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (deviceState.error != null) {
      return _buildErrorWidget(deviceState.error!);
    }

    if (deviceState.devices.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          _loadDevices();
        },
        child: _buildEmptyStateWidget(),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadDevices();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          bottom: 0, // Navigation spacing handled by floating buttons positioning
        ),
        child: Column(
          children: [
            if (deviceState.error != null) _buildErrorBanner(deviceState.error!),
            ...deviceState.devices.map((device) => Padding(
              padding: EdgeInsets.only(
                bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ),
              child: DeviceListItemWidget(
                device: device,
                onDelete: () => _handleDeleteDevice(device.id, device.nickname),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String error) {
    return Container(
      margin: EdgeInsets.only(
        bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
      ),
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.error,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Theme.of(context).colorScheme.error,
            size: ResponsiveUtils.responsiveIconSize(context, 20),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ),
          IconButton(
            onPressed: () {
              ref.read(trainingDeviceControllerProvider.notifier).clearError();
            },
            icon: Icon(
              Icons.close,
              color: Theme.of(context).colorScheme.error,
              size: ResponsiveUtils.responsiveIconSize(context, 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateWidget() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
        top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
        bottom: 0, // Navigation spacing handled by floating buttons positioning
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6, // Minimum height for pull-to-refresh
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.devices_outlined,
              size: ResponsiveUtils.responsiveIconSize(context, 64),
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            Text(
              'No devices yet',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Text(
              'Add your first training device to get started',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: ResponsiveUtils.responsiveIconSize(context, 64),
                color: Theme.of(context).colorScheme.error,
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
              Text(
                'Error loading devices',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              Text(
                error,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
              ElevatedButton(
                onPressed: _loadDevices,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
  }

  Widget _buildNotSignedInWidget() {
    return Center(
      child: Padding(
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.login_outlined,
                size: ResponsiveUtils.responsiveIconSize(context, 64),
                color: Theme.of(context).colorScheme.primary,
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
              Text(
                'Sign In Required',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              Text(
                'Please sign in to manage your devices',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
  }

  void _navigateToAddDevice() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddDevicePage(),
      ),
    ).then((_) {
      // Refresh the list when returning from add device page
      _loadDevices();
    });
  }

  void _handleDeleteDevice(String deviceId, String nickname) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Device'),
          content: Text('Are you sure you want to delete "$nickname"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final messenger = ScaffoldMessenger.of(context);
                final colorScheme = Theme.of(context).colorScheme;
                
                final success = await ref
                    .read(trainingDeviceControllerProvider.notifier)
                    .deleteDevice(deviceId);
                
                if (success && mounted) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        '$nickname deleted successfully',
                        style: TextStyle(color: colorScheme.onPrimary),
                      ),
                      backgroundColor: colorScheme.primary,
                    ),
                  );
                }
              },
              child: Text(
                'Delete',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}