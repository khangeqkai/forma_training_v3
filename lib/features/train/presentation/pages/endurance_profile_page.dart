import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../core/widgets/standardized_add_button.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../widgets/endurance_profile_card.dart';
import 'endurance_profile_edit_page.dart';

class EnduranceProfilePage extends ConsumerStatefulWidget {
  const EnduranceProfilePage({super.key});

  @override
  ConsumerState<EnduranceProfilePage> createState() =>
      _EnduranceProfilePageState();
}

class _EnduranceProfilePageState extends ConsumerState<EnduranceProfilePage> {
  late EnduranceProfileEntity currentProfile;

  @override
  void initState() {
    super.initState();
    currentProfile = EnduranceProfileEntity.defaultProfile;
  }

  Future<void> _handleEdit() async {
    final updatedProfile = await Navigator.push<EnduranceProfileEntity>(
      context,
      MaterialPageRoute(
        builder: (context) => EnduranceProfileEditPage(
          profile: currentProfile,
        ),
      ),
    );

    if (updatedProfile != null && mounted) {
      setState(() {
        currentProfile = updatedProfile;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    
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
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                          height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                          decoration: const BoxDecoration(
                            color: Colors.transparent,
                          ),
                          child: Icon(
                            Icons.timer,
                            color: Theme.of(context).colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                          ),
                        ),
                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.smMd)),
                        Expanded(
                          child: Text(
                            AppStrings.endurance,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                                      ResponsiveUtils.responsiveFontScale(context),
                                  height: 1.0,
                                ),
                          ),
                        ),

                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                        const PairDeviceButton(),
                      ],
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),

                    Expanded(
                      child: Center(
                        child: EnduranceProfileCard(
                          profile: currentProfile,
                          onTap: () {
                            // TODO: Navigate to endurance training session
                          },
                          onEdit: _handleEdit,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            StandardizedBackButton(
              onPressed: () => Navigator.of(context).pop(),
            ),
            StandardizedAddButton(
              onPressed: () {
                // TODO: Add functionality to create new endurance profile
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Add new profile - Coming soon'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}