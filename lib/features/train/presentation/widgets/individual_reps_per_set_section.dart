import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';

class IndividualRepsPerSetSection extends StatelessWidget {
  final int sets;
  final List<int> repsPerSet;
  final Function(List<int>) onRepsPerSetChanged;

  const IndividualRepsPerSetSection({
    super.key,
    required this.sets,
    required this.repsPerSet,
    required this.onRepsPerSetChanged,
  });

  void _updateRepsForSet(int setIndex, int delta) {
    // Ensure we have the right number of entries
    List<int> updatedReps = List<int>.from(repsPerSet);
    
    // Pad or trim the list to match the number of sets
    while (updatedReps.length < sets) {
      // Use the last available reps value, or 12 if list is empty
      final defaultReps = updatedReps.isNotEmpty ? updatedReps.last : 12;
      updatedReps.add(defaultReps);
    }
    if (updatedReps.length > sets) {
      updatedReps = updatedReps.take(sets).toList();
    }
    
    // Update the specific set's reps
    if (setIndex < updatedReps.length) {
      final newReps = (updatedReps[setIndex] + delta).clamp(1, 99);
      updatedReps[setIndex] = newReps;
      onRepsPerSetChanged(updatedReps);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ensure we have the right number of reps entries
    List<int> currentReps = List<int>.from(repsPerSet);
    while (currentReps.length < sets) {
      // Use the last available reps value, or 12 if list is empty  
      final defaultReps = currentReps.isNotEmpty ? currentReps.last : 12;
      currentReps.add(defaultReps);
    }
    if (currentReps.length > sets) {
      currentReps = currentReps.take(sets).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reps Management',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height18,
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(
                  context, AppBorderRadius.medium),
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          ),
          child: Column(
            children: List.generate(sets, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < sets - 1 
                      ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
                      : 0,
                ),
                child: _buildSetRow(context, index + 1, currentReps[index]),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSetRow(BuildContext context, int setNumber, int reps) {
    return Row(
      children: [
        // Set label (left)
        Expanded(
          flex: 1,
          child: Text(
            'Set $setNumber',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height16,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
        // Reps counter (right)
        Expanded(
          flex: 2,
          child: _buildRepsCounter(context, setNumber - 1, reps),
        ),
      ],
    );
  }

  Widget _buildRepsCounter(BuildContext context, int setIndex, int reps) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Decrease button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              _updateRepsForSet(setIndex, -1);
            },
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(
                  context, AppBorderRadius.small),
            ),
            child: Container(
              padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
              ),
              child: Transform.rotate(
                angle: -1.5708, // -90 degrees to point left
                child: Icon(
                  Icons.change_history,
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.5),
                  size: ResponsiveUtils.responsiveIconSize(context, 18),
                ),
              ),
            ),
          ),
        ),
        // Reps value display
        SizedBox(
          width: ResponsiveUtils.responsiveSpacing(context, 60),
          child: Center(
            child: Text(
              reps.toString(),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: GridTypography.size36 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w500,
                    height: 1.0,
                  ),
            ),
          ),
        ),
        // Increase button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              _updateRepsForSet(setIndex, 1);
            },
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(
                  context, AppBorderRadius.small),
            ),
            child: Container(
              padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
              ),
              child: Transform.rotate(
                angle: 1.5708, // 90 degrees to point right
                child: Icon(
                  Icons.change_history,
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.5),
                  size: ResponsiveUtils.responsiveIconSize(context, 18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}