import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../controllers/profile_controller.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../../climbing_metrics/presentation/providers/climbing_metrics_providers.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../widgets/profile_edit_form.dart';

class ProfileEditPage extends ConsumerStatefulWidget {
  const ProfileEditPage({super.key});

  @override
  ConsumerState<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends ConsumerState<ProfileEditPage> {
  @override
  void initState() {
    super.initState();
    _loadClimbingMetrics();
  }

  void _loadClimbingMetrics() {
    // Load climbing metrics after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileState = ref.read(profileControllerProvider);
      if (profileState.profile != null) {
        ref
            .read(climbingMetricsControllerProvider.notifier)
            .getClimbingMetrics(profileState.profile!.userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final climbingMetricsState = ref.watch(climbingMetricsControllerProvider);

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
                    'Edit Profile',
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
                  child: profileState.profile == null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_outline,
                                size: 64,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No profile found',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.outline,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Please create a profile first',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.outline,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          padding: AppEdgeInsets.md,
                          child: profileState.isLoading
                              ? const Center(
                                  child: Padding(
                                    padding: AppEdgeInsets.xl,
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : ProfileEditForm(
                                  profile: profileState.profile!,
                                  climbingMetrics: climbingMetricsState.metrics,
                                  isMetricUnits: profileState.isMetricUnits,
                                  onSave: (name, updatedMetrics) => _handleSave(
                                    context,
                                    ref,
                                    name,
                                    updatedMetrics,
                                  ),
                                  onCancel: () => _handleCancel(context),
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

  void _handleSave(
    BuildContext context,
    WidgetRef ref,
    String name,
    ClimbingMetricsEntity? updatedMetrics,
  ) async {
    final currentProfile = ref.read(profileControllerProvider).profile;
    if (currentProfile == null) return;

    // Show loading indicator
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 16),
              Text('Saving profile...'),
            ],
          ),
          duration: Duration(seconds: 10),
        ),
      );
    }

    // Update profile name
    await ref.read(profileControllerProvider.notifier).updateProfile(
          profile: currentProfile,
          name: name,
        );

    // Update climbing metrics if provided
    if (updatedMetrics != null) {
      final climbingMetricsRepository =
          ref.read(climbingMetricsRepositoryProvider);
      await climbingMetricsRepository.updateClimbingMetrics(updatedMetrics);

      // Refresh climbing metrics state
      ref
          .read(climbingMetricsControllerProvider.notifier)
          .getClimbingMetrics(updatedMetrics.userId);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      final updatedState = ref.read(profileControllerProvider);
      if (updatedState.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${updatedState.error}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved successfully'),
          ),
        );

        // Navigate back to profile page
        Navigator.of(context).pop();
      }
    }
  }

  void _handleCancel(BuildContext context) {
    Navigator.of(context).pop();
  }
}
