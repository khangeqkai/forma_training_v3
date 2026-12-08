import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/profile_menu_list_widget.dart';
import '../../../../core/theme/bottom_bar_geometry.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  void _loadProfile() {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser != null) {
      ref.read(profileControllerProvider.notifier).getProfile(currentUser.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final currentUser = ref.watch(currentUserProvider);

        return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false, // Let MainNavigationPage handle bottom padding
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
                          'Profile',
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
                  _loadProfile();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    left: ResponsiveUtils.responsiveSpacing(context, 16),
                    right: ResponsiveUtils.responsiveSpacing(context, 16),
                    top: 0,
                    bottom: BottomBarGeometry.of(context).contentClearance,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              if (profileState.isLoading)
                const Center(
                  child: Padding(
                    padding: AppEdgeInsets.xl,
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (profileState.error != null)
                _buildErrorWidget(profileState.error!)
              else if (profileState.profile != null)
                ProfileInfoCard(
                  profile: profileState.profile!,
                  isMetricUnits: profileState.isMetricUnits,
                )
              else if (currentUser != null)
                _buildNoProfileWidget()
              else
                _buildNotSignedInWidget(),
              AppSizedBox.heightLg,
              const ProfileMenuListWidget(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Card(
      margin: AppEdgeInsets.md,
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            AppSizedBox.heightMd,
            Text(
              'Error loading profile',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
            AppSizedBox.heightSm,
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
              textAlign: TextAlign.center,
            ),
            AppSizedBox.heightMd,
            ElevatedButton(
              onPressed: _loadProfile,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoProfileWidget() {
    return Card(
      margin: AppEdgeInsets.md,
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Column(
          children: [
            Icon(
              Icons.person_add_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            AppSizedBox.heightMd,
            Text(
              'Complete Your Profile',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            AppSizedBox.heightSm,
            Text(
              'Set up your profile to track your climbing progress',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
              textAlign: TextAlign.center,
            ),
            AppSizedBox.heightMd,
            Text(
              'Profile setup is currently disabled',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotSignedInWidget() {
    return Card(
      margin: AppEdgeInsets.md,
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Column(
          children: [
            Icon(
              Icons.login_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            AppSizedBox.heightMd,
            Text(
              'Sign In Required',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            AppSizedBox.heightSm,
            Text(
              'Please sign in to access your profile',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

}
