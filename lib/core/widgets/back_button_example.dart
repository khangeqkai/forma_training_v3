import 'package:flutter/material.dart';
import '../theme/spacing.dart';
import 'consistent_back_button.dart';

// RECOMMENDED: Use StandardizedBackButton for consistent positioning
class ExamplePageWithStandardizedBackButton extends StatelessWidget {
  const ExamplePageWithStandardizedBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: Padding(
              padding: AppEdgeInsets.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16), // Space for back button
                  // Add left padding to account for back button
                  Padding(
                    padding: const EdgeInsets.only(left: 55),
                    child: Text(
                      'Page Title',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  // Rest of your content
                ],
              ),
            ),
          ),
          
          // Standardized back button - automatically positioned like nav bar
          const StandardizedBackButton(),
        ],
      ),
    );
  }
}

// Example 2: Custom positioned back button
class CustomPositionedExample extends StatelessWidget {
  const CustomPositionedExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Your content here
          
          // Custom positioned back button
          PositionedBackButton(
            top: MediaQuery.of(context).padding.top + 20,
            left: 20,
            onPressed: () {
              // Custom navigation logic
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

// Example 3: Inline usage (not positioned)
class InlineBackButtonExample extends StatelessWidget {
  const InlineBackButtonExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Padding(
              padding: AppEdgeInsets.md,
              child: Row(
                children: [
                  const ConsistentBackButton(),
                  const SizedBox(width: 16),
                  Text(
                    'Page Title',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            // Rest of your content
          ],
        ),
      ),
    );
  }
}

// Example 4: Customized appearance
class CustomizedBackButtonExample extends StatelessWidget {
  const CustomizedBackButtonExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: AppEdgeInsets.md,
          child: ConsistentBackButton(
            icon: Icons.close, // Different icon
            iconColor: Theme.of(context).colorScheme.primary,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            onPressed: () {
              // Custom action
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
    );
  }
}