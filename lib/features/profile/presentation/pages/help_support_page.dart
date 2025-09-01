import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../widgets/profile_menu_item_widget.dart';

class HelpSupportPage extends ConsumerWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    'Help & Support',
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
                      children: [
                        _buildSection(
                          context: context,
                          title: 'Frequently Asked Questions',
                          children: [
                            ProfileMenuItemWidget(
                              icon: Icons.device_hub_outlined,
                              title: 'Connecting to Devices',
                              subtitle:
                                  'How to pair with your climbing training device',
                              onTap: () =>
                                  _handleFAQ(context, 'device_connection'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.fitness_center_outlined,
                              title: 'Training Sessions',
                              subtitle: 'Setting up and tracking your workouts',
                              onTap: () =>
                                  _handleFAQ(context, 'training_sessions'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.terrain_outlined,
                              title: 'Climbing Grades',
                              subtitle: 'Understanding the grading system',
                              onTap: () =>
                                  _handleFAQ(context, 'climbing_grades'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.analytics_outlined,
                              title: 'Progress Tracking',
                              subtitle: 'How to view and analyze your progress',
                              onTap: () =>
                                  _handleFAQ(context, 'progress_tracking'),
                            ),
                          ],
                        ),
                        AppSizedBox.heightLg,
                        _buildSection(
                          context: context,
                          title: 'Getting Started',
                          children: [
                            ProfileMenuItemWidget(
                              icon: Icons.play_circle_outline,
                              title: 'Quick Start Guide',
                              subtitle: 'Get up and running in minutes',
                              onTap: () => _handleGuide(context, 'quick_start'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.school_outlined,
                              title: 'Training Basics',
                              subtitle:
                                  'Learn the fundamentals of climbing training',
                              onTap: () =>
                                  _handleGuide(context, 'training_basics'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.tips_and_updates_outlined,
                              title: 'Best Practices',
                              subtitle: 'Tips for effective training',
                              onTap: () =>
                                  _handleGuide(context, 'best_practices'),
                            ),
                          ],
                        ),
                        AppSizedBox.heightLg,
                        _buildSection(
                          context: context,
                          title: 'Contact Support',
                          children: [
                            ProfileMenuItemWidget(
                              icon: Icons.email_outlined,
                              title: 'Email Support',
                              subtitle: 'support@formaclimbing.com',
                              onTap: () => _handleContact(context, 'email'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.chat_bubble_outline,
                              title: 'Live Chat',
                              subtitle: 'Chat with our support team',
                              onTap: () => _handleContact(context, 'chat'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.bug_report_outlined,
                              title: 'Report a Bug',
                              subtitle: 'Help us improve the app',
                              onTap: () =>
                                  _handleContact(context, 'bug_report'),
                            ),
                          ],
                        ),
                        AppSizedBox.heightLg,
                        _buildSection(
                          context: context,
                          title: 'Community',
                          children: [
                            ProfileMenuItemWidget(
                              icon: Icons.forum_outlined,
                              title: 'Community Forum',
                              subtitle: 'Connect with other climbers',
                              onTap: () => _handleCommunity(context, 'forum'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.facebook_outlined,
                              title: 'Social Media',
                              subtitle: 'Follow us for updates and tips',
                              onTap: () =>
                                  _handleCommunity(context, 'social_media'),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.article_outlined,
                              title: 'Blog',
                              subtitle: 'Training articles and insights',
                              onTap: () => _handleCommunity(context, 'blog'),
                            ),
                          ],
                        ),
                        AppSizedBox.heightXl,
                        _buildEmergencyNote(context),
                      ],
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

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppEdgeInsets.horizontalSm,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        AppSizedBox.heightSm,
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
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

  Widget _buildEmergencyNote(BuildContext context) {
    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color:
            Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_outlined,
            color: Theme.of(context).colorScheme.error,
            size: 20,
          ),
          AppSizedBox.widthSm,
          Expanded(
            child: Text(
              'For training-related injuries or emergencies, please contact your healthcare provider or emergency services immediately.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleFAQ(BuildContext context, String faqTopic) {
    final content = _getFAQContent(faqTopic);
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: 450,
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.primaryContainer.withValues(alpha: 0.9),
                        colorScheme.secondary.withValues(alpha: 0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: GradientBoxBorder(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primary.withValues(alpha: 0.5),
                          colorScheme.secondaryContainer.withValues(alpha: 0.5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Help Icon
                        Container(
                          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colorScheme.primary.withValues(alpha: 0.2),
                                colorScheme.secondaryContainer.withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.help_outline,
                            color: colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(context, 32),
                          ),
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Title
                        Text(
                          content['title'] ?? 'Help Topic',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Content
                        Flexible(
                          child: SingleChildScrollView(
                            child: Text(
                              content['content'] ?? 'Content not available',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface.withValues(alpha: 0.8),
                                fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                                    ResponsiveUtils.responsiveFontScale(context),
                              ),
                            ),
                          ),
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Close Button
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Close'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleGuide(BuildContext context, String guideTopic) {
    _showComingSoonSnackBar(context, 'Training guide');
  }

  void _handleContact(BuildContext context, String contactMethod) {
    switch (contactMethod) {
      case 'email':
        _showComingSoonSnackBar(context, 'Email support');
        break;
      case 'chat':
        _showComingSoonSnackBar(context, 'Live chat');
        break;
      case 'bug_report':
        _showComingSoonSnackBar(context, 'Bug reporting');
        break;
    }
  }

  void _handleCommunity(BuildContext context, String communityType) {
    _showComingSoonSnackBar(context, 'Community features');
  }

  void _showComingSoonSnackBar(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Map<String, String> _getFAQContent(String faqTopic) {
    switch (faqTopic) {
      case 'device_connection':
        return {
          'title': 'Connecting to Devices',
          'content': '''To connect your climbing training device:

1. Make sure Bluetooth is enabled on your phone
2. Turn on your training device
3. Go to the Device Settings page in the app
4. Tap "Scan for Devices"
5. Select your device from the list
6. Follow any pairing instructions

If you're having trouble connecting, try:
• Moving closer to your device
• Turning Bluetooth off and on again
• Restarting both devices
• Checking that your device is not connected to another phone''',
        };
      case 'training_sessions':
        return {
          'title': 'Training Sessions',
          'content': '''Setting up training sessions:

1. Connect your training device first
2. Go to the Train tab
3. Choose your workout type
4. Set your training parameters
5. Start your session

During training:
• Monitor your progress in real-time
• Follow the guided exercises
• Take breaks as needed
• End the session when complete

Your session data will be automatically saved to your training history.''',
        };
      case 'climbing_grades':
        return {
          'title': 'Climbing Grades',
          'content': '''The app supports dual climbing grades:

Bouldering Grades:
• V-scale (V0, V1, V2, etc.)
• Fontainebleau (Font scale)

Sport Climbing Grades:
• YDS (Yosemite Decimal System)
• French scale
• Ewbank scale

You can set different grades for bouldering and sport climbing in your profile. This helps track progress in both disciplines separately.

To update your grades:
1. Go to Profile tab
2. Tap "Edit Profile"
3. Update your current climbing grades
4. Save changes''',
        };
      case 'progress_tracking':
        return {
          'title': 'Progress Tracking',
          'content': '''Track your climbing progress with:

Training History:
• View all completed sessions
• See progress over time
• Analyze performance metrics

Analytics:
• Strength trends
• Session frequency
• Goal achievement
• Personal records

To view your progress:
1. Go to the Analytics tab
2. Select time period
3. Review metrics and charts
4. Set new goals based on progress

Regular training and consistent tracking will help you see improvements over time.''',
        };
      default:
        return {
          'title': 'Help Topic',
          'content': 'Information for this topic will be available soon.',
        };
    }
  }
}
