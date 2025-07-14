import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/config/app_strings.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/presentation/widgets/profile_info_card.dart';
import '../../../profile/presentation/widgets/profile_edit_form.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  void _loadProfile() {
    final authState = ref.watch(authControllerProvider);
    if (authState.user != null) {
      ref.read(profileControllerProvider.notifier).getProfile(authState.user!.id);
    }
  }

  void _handleEdit() {
    setState(() {
      _isEditing = true;
    });
  }

  void _handleCancel() {
    setState(() {
      _isEditing = false;
    });
  }

  void _handleSave(String name, double weight, double height, String? boulderingScale, String? boulderingGrade, String? sportClimbingScale, String? sportClimbingGrade) async {
    final profileState = ref.read(profileControllerProvider);
    
    if (profileState.profile != null) {
      await ref.read(profileControllerProvider.notifier).updateProfile(
        profile: profileState.profile!,
        name: name,
        weight: weight,
        height: height,
        isWeightMetric: true, // ProfileEditForm always returns metric values
        isHeightMetric: true, // ProfileEditForm always returns metric values
        boulderingScale: boulderingScale,
        boulderingGrade: boulderingGrade,
        sportClimbingScale: sportClimbingScale,
        sportClimbingGrade: sportClimbingGrade,
      );
      
      // Check if update was successful
      final updatedState = ref.read(profileControllerProvider);
      if (updatedState.error == null && !updatedState.isLoading) {
        setState(() {
          _isEditing = false;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.profileSaved),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        backgroundColor: theme.colorScheme.inversePrimary,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadProfile();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: _buildBody(context, profileState),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProfileState profileState) {
    if (profileState.isLoading) {
      return _buildLoadingState(context);
    }
    
    if (profileState.error != null) {
      return _buildErrorState(context, profileState.error!);
    }
    
    if (profileState.profile == null) {
      return _buildEmptyState(context);
    }
    
    return Column(
      children: [
        if (_isEditing)
          ProfileEditForm(
            profile: profileState.profile!,
            isMetricUnits: profileState.isMetricUnits,
            onSave: _handleSave,
            onCancel: _handleCancel,
          )
        else
          ProfileInfoCard(
            profile: profileState.profile!,
            isMetricUnits: profileState.isMetricUnits,
            onEdit: _handleEdit,
          ),
        AppSizedBox.heightMd,
      ],
    );
  }


  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: AppEdgeInsets.xl,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 100),
          Icon(
            Icons.person_outline,
            size: 80,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
          AppSizedBox.heightLg,
          Text(
            'No Profile Found',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          AppSizedBox.heightSm,
          Text(
            'Please complete your onboarding process to set up your profile.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          AppSizedBox.heightLg,
          ElevatedButton(
            onPressed: _loadProfile,
            child: const Text(AppStrings.retry),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: AppEdgeInsets.xl,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 100),
          CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
          AppSizedBox.heightLg,
          Text(
            AppStrings.loading,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: AppEdgeInsets.xl,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 100),
          Icon(
            Icons.error_outline,
            size: 80,
            color: theme.colorScheme.error,
          ),
          AppSizedBox.heightLg,
          Text(
            'Error Loading Profile',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          AppSizedBox.heightSm,
          Text(
            error,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          AppSizedBox.heightLg,
          ElevatedButton(
            onPressed: () {
              ref.read(profileControllerProvider.notifier).clearError();
              _loadProfile();
            },
            child: const Text(AppStrings.tryAgain),
          ),
        ],
      ),
    );
  }

}