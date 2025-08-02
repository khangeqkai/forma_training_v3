import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../domain/entities/session_rating_entity.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/theme/spacing.dart';

class SessionRatingModal extends StatefulWidget {
  final SessionRating? initialRating;
  final Function(SessionRating) onRatingChanged;

  const SessionRatingModal({
    super.key,
    this.initialRating,
    required this.onRatingChanged,
  });

  @override
  State<SessionRatingModal> createState() => _SessionRatingModalState();
}

class _SessionRatingModalState extends State<SessionRatingModal> {
  late FixedExtentScrollController _scrollController;
  late SessionRating _selectedRating;

  @override
  void initState() {
    super.initState();

    // Set default rating if none provided
    _selectedRating = widget.initialRating ?? const SessionRating.feltGreat();

    // Set scroll controller to correct initial position
    final ratings = SessionRating.allRatings;

    int initialIndex = 0;
    for (int i = 0; i < ratings.length; i++) {
      if (ratings[i].runtimeType == _selectedRating.runtimeType) {
        initialIndex = i;
        break;
      }
    }

    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final bottomPadding = mediaQuery.padding.bottom;
    final topPadding = mediaQuery.padding.top;

    // Calculate modal height dynamically - ensure it doesn't exceed screen bounds
    // Leave space for: top safe area + some margin + bottom safe area + margin
    final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
    final modalHeight = 373.0.clamp(300.0, maxModalHeight);

    return Container(
      height: modalHeight,
      margin: EdgeInsets.only(
        bottom: bottomPadding,
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colorScheme.surface.withValues(alpha: 0.5),
                  colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary,
                    colorScheme.secondaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Header with title
                Container(
                  height: ResponsiveUtils.responsiveSpacing(context, 60),
                  padding: EdgeInsets.only(
                    top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                  ),
                  child: Text(
                    'Rate your session',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                  ),
                ),
                // Session rating picker
                Expanded(
                  child: CupertinoPicker(
                    scrollController: _scrollController,
                    itemExtent: 44,
                    onSelectedItemChanged: (index) {
                      final ratings = SessionRating.allRatings;
                      setState(() {
                        _selectedRating = ratings[index];
                      });
                      widget.onRatingChanged(ratings[index]);
                    },
                    children: SessionRating.allRatings.map((rating) => 
                      Center(
                        child: Text(
                          rating.displayName,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ).toList(),
                  ),
                ),
                // Continue button
                Container(
                  height: ResponsiveUtils.responsiveSpacing(context, 60),
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'continue',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                  fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 15) *
                                      ResponsiveUtils.responsiveFontScale(context),
                                ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}