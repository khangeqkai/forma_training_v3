import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_edit_form.dart';

class ProfileEditPage extends ConsumerWidget {
  const ProfileEditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'page_accessed',
      feature: 'profile',
      context: {
        'page_type': 'profile_edit',
        'user_intent': 'edit_profile',
        'access_method': 'profile_menu',
      },
    );

    final profileState = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary, // White text for auth theme
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.primary, // White back button
        ),
      ),
      body: profileState.profile == null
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
    LoggerService.logUserAction(
      action: 'profile_save_initiated',
      feature: 'profile',
      context: {
        'access_method': 'profile_edit_page',
        'has_name_change': name != ref.read(profileControllerProvider).profile?.name,
        'has_weight_change': weight != ref.read(profileControllerProvider).profile?.weightKg,
        'has_height_change': height != ref.read(profileControllerProvider).profile?.heightCm,
        'has_bouldering_grade': boulderingGrade != null,
        'has_sport_grade': sportClimbingGrade != null,
      },
    );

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
        LoggerService.logError(
          action: 'profile_save_failed',
          feature: 'profile',
          errorMessage: 'Failed to save profile',
          error: updatedState.error,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${updatedState.error}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      } else {
        LoggerService.logBusinessEvent(
          event: 'profile_saved_success',
          feature: 'profile',
          result: 'success',
          context: {
            'access_method': 'profile_edit_page',
          },
        );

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
    LoggerService.logUserAction(
      action: 'profile_edit_cancelled',
      feature: 'profile',
      context: {
        'access_method': 'profile_edit_page',
      },
    );

    Navigator.of(context).pop();
  }
}