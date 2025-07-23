import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_edit_form.dart';

class ProfileEditPage extends ConsumerWidget {
  const ProfileEditPage({super.key});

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
                  padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  child: Text(
                    'Edit Profile',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: (Theme.of(context).textTheme.headlineMedium?.fontSize ?? 28) *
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
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Please create a profile first',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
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
                                  isMetricUnits: profileState.isMetricUnits,
                                  onSave: (name, weight, height, boulderingScale, boulderingGrade, sportClimbingScale, sportClimbingGrade) =>
                                      _handleSave(
                                    context,
                                    ref,
                                    name,
                                    weight,
                                    height,
                                    boulderingScale,
                                    boulderingGrade,
                                    sportClimbingScale,
                                    sportClimbingGrade,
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
    double weight,
    double height,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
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

    await ref.read(profileControllerProvider.notifier).updateProfile(
          profile: currentProfile,
          name: name,
          weight: weight,
          height: height,
          isWeightMetric: ref.read(profileControllerProvider).isMetricUnits,
          isHeightMetric: ref.read(profileControllerProvider).isMetricUnits,
          boulderingScale: boulderingScale,
          boulderingGrade: boulderingGrade,
          sportClimbingScale: sportClimbingScale,
          sportClimbingGrade: sportClimbingGrade,
        );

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