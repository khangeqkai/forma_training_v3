import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/circular_icon_button.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/training_device_controller.dart';
import '../widgets/device_list_item_widget.dart';
import '../widgets/create_device_dialog.dart';
import '../../domain/entities/training_device_entity.dart';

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
                // Header section with title and pair device button
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title - give it more space
                          Expanded(
                            child: Text(
                              'Device Tags',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                                    ResponsiveUtils.responsiveFontScale(context),
                                height: 1.0,
                              ),
                            ),
                          ),

                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                          // Pair Device button
                          const PairDeviceButton(),
                        ],
                      ),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),
                    ],
                  ),
                ),
                // Scrollable content
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _loadDevices();
                    },
                    child: _buildContent(context, deviceState, currentUser),
                  ),
                ),
              ],
            ),
          ),
            // Back button positioned at bottom-left (matching StandardizedBackButton positioning)
            Positioned(
              left: MediaQuery.of(context).size.width < 360 ? AppSpacing.smMd : AppSpacing.md, // Match sideSpacing
              bottom: MediaQuery.of(context).viewPadding.bottom + AppSpacing.sm + AppSpacing.smMd, // Match add button exactly
              child: CircularIconButton(
                icon: Icons.arrow_back,
                onPressed: () => Navigator.of(context).maybePop(),
                iconColor: Theme.of(context).colorScheme.onSurface,
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
            ),
            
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
      return const SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(64.0),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (deviceState.error != null) {
      return _buildErrorWidget(deviceState.error!);
    }

    if (deviceState.devices.isEmpty) {
      return _buildEmptyStateWidget();
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        left: ResponsiveUtils.responsiveSpacing(context, 16),
        right: ResponsiveUtils.responsiveSpacing(context, 16),
        top: 0,
        bottom: 0, // Navigation spacing handled by main navigation
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (deviceState.error != null) _buildErrorBanner(deviceState.error!),
          ...(_getSortedDevices(deviceState.devices)).asMap().entries.map((entry) {
            final index = entry.key;
            final device = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
              ),
              child: DeviceListItemWidget(
                device: device,
                orderNumber: index + 1,
              ),
            );
          }),
          // Add bottom spacing for floating button
          SizedBox(height: (MediaQuery.of(context).size.width < 360 ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard) + 
                           MediaQuery.of(context).viewPadding.bottom),
        ],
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
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Center(
        child: Padding(
            padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.2),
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
        ),
      );
  }

  Widget _buildNotSignedInWidget() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Center(
        child: Padding(
            padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.2),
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
        ),
      );
  }

  List<TrainingDeviceEntity> _getSortedDevices(List<TrainingDeviceEntity> devices) {
    // Create a copy to avoid modifying the original list
    final sortedDevices = List<TrainingDeviceEntity>.from(devices);
    
    // Sort devices: standard device first, then by creation date
    sortedDevices.sort((a, b) {
      // Standard device always comes first
      if (a.id == '00000000-0000-0000-0000-000000000001' && b.id != '00000000-0000-0000-0000-000000000001') return -1;
      if (a.id != '00000000-0000-0000-0000-000000000001' && b.id == '00000000-0000-0000-0000-000000000001') return 1;
      
      // If both are standard or both are not standard, sort by creation date (oldest first)
      return a.createdAt.compareTo(b.createdAt);
    });
    
    return sortedDevices;
  }


  void _navigateToAddDevice() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return CreateDeviceDialog(
          onUpdate: () {
            _loadDevices(); // Refresh the list after creation
          },
        );
      },
    );
  }

}