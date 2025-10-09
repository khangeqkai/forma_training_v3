import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../powersync.dart';
import '../../../../models/schema.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../providers/training_profile_providers.dart';

/// Page shown after completing a training session
/// Allows user to save or discard the session data
class TrainingSessionSavePage extends ConsumerStatefulWidget {
  final String profileId;
  final String sessionTempId;

  const TrainingSessionSavePage({
    super.key,
    required this.profileId,
    required this.sessionTempId,
  });

  @override
  ConsumerState<TrainingSessionSavePage> createState() =>
      _TrainingSessionSavePageState();
}

class _TrainingSessionSavePageState
    extends ConsumerState<TrainingSessionSavePage> {
  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(
        trainingProfileByIdProvider(profileId: widget.profileId));

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          width: double.infinity,
          height: double.infinity,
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
          child: profileAsync.when(
            data: (profile) {
              if (profile == null) {
                return const Center(child: Text('Profile not found'));
              }
              return _buildContent(context, profile);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, TrainingProfileEntity profile) {
    return Stack(
      children: [
        // Main content
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, 24.0),
              vertical: ResponsiveUtils.responsiveSpacing(context, 24.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  'Training Complete',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 8.0)),

                // Subtitle
                Text(
                  'Review your session and save your progress',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.7),
                      ),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 32.0)),

                // Session Summary Card
                _buildSummaryCard(context, profile),
              ],
            ),
          ),
        ),

        // Bottom buttons
        UnifiedBottomBar.saveOrDiscard(
          onSave: () => _handleSave(profile),
          onDiscard: _handleDiscard,
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, TrainingProfileEntity profile) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getSessionSummary(profile),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final summary = snapshot.data!;
        final completedReps = summary['completedReps'] as int;
        final totalWorkReps = summary['totalWorkReps'] as int;
        final completedSets = summary['completedSets'] as int;
        final totalSets = summary['totalSets'] as int;
        final duration = summary['duration'] as String;
        final allRepsCompleted = summary['allRepsCompleted'] as bool;

        return Container(
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, 24.0),
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile name
              Text(
                profile.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 24.0)),

              // Stats
              _buildStatRow(
                context,
                'Reps Completed',
                '$completedReps / $totalWorkReps',
                allRepsCompleted,
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 16.0)),

              _buildStatRow(
                context,
                'Sets Completed',
                '$completedSets / $totalSets',
                completedSets == totalSets,
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 16.0)),

              _buildStatRow(
                context,
                'Duration',
                duration,
                true,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatRow(
      BuildContext context, String label, String value, bool isComplete) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
              ),
        ),
        Row(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (isComplete) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<Map<String, dynamic>> _getSessionSummary(
      TrainingProfileEntity profile) async {
    // Query breakdown records to count completed reps
    final records = await db.getAll(
      'SELECT * FROM $trainingBreakdownLocalTable WHERE session_temp_id = ? ORDER BY started_at ASC',
      [widget.sessionTempId],
    );

    // Count only successfully completed reps (rep_outcome = 'success')
    final successfulReps = records.where((record) => record['rep_outcome'] == 'success').toList();
    final completedReps = successfulReps.length;
    final totalWorkReps = profile.workRepCount;
    final totalSets = profile.setCount;

    // Calculate completed sets (only sets where ALL work reps were successful)
    final completedSets = _calculateCompletedSets(profile, records);

    // Calculate actual duration from breakdown timestamps
    String duration = '0s';
    if (records.isNotEmpty) {
      final firstRepStart = DateTime.parse(records.first['started_at'] as String);
      final lastRepEnd = DateTime.parse(records.last['completed_at'] as String);
      final durationSeconds = lastRepEnd.difference(firstRepStart).inSeconds;

      // Format duration as "Xm Ys" or "Xs"
      if (durationSeconds >= 60) {
        final minutes = durationSeconds ~/ 60;
        final seconds = durationSeconds % 60;
        duration = '${minutes}m ${seconds}s';
      } else {
        duration = '${durationSeconds}s';
      }
    }

    // Check if all reps completed successfully
    final allRepsCompleted = completedReps >= totalWorkReps;

    return {
      'completedReps': completedReps,
      'totalWorkReps': totalWorkReps,
      'completedSets': completedSets,
      'totalSets': totalSets,
      'duration': duration,
      'allRepsCompleted': allRepsCompleted,
    };
  }

  int _calculateCompletedSets(TrainingProfileEntity profile, List<Map<String, Object?>> records) {
    int completedSets = 0;
    int repCounter = 0;

    for (var set in profile.sets) {
      // Count only work reps in this set
      final workRepsInSet =
          set.repetitions.where((r) => r.type != RepetitionType.rest).length;

      // Check if all work reps in this set were successful
      bool allRepsSuccessful = true;
      for (int i = 0; i < workRepsInSet; i++) {
        final recordIndex = repCounter + i;
        if (recordIndex >= records.length) {
          // Missing record - set not completed
          allRepsSuccessful = false;
          break;
        }

        final outcome = records[recordIndex]['rep_outcome'] as String?;
        if (outcome != 'success') {
          // Failed rep - set not completed
          allRepsSuccessful = false;
          break;
        }
      }

      if (allRepsSuccessful) {
        completedSets++;
      } else {
        // Set not fully successful - stop counting
        break;
      }

      repCounter += workRepsInSet;
    }

    return completedSets;
  }

  Future<void> _handleSave(TrainingProfileEntity profile) async {
    try {
      debugPrint('💾 [SavePage] Starting save transaction...');

      // Get session summary
      final summary = await _getSessionSummary(profile);
      final completedReps = summary['completedReps'] as int;
      final completedSets = summary['completedSets'] as int;
      final allRepsCompleted = summary['allRepsCompleted'] as bool;

      // Query local records to get session timestamps
      final localRecords = await db.getAll(
        'SELECT * FROM $trainingBreakdownLocalTable WHERE session_temp_id = ? ORDER BY started_at ASC',
        [widget.sessionTempId],
      );

      // Calculate actual session duration from first rep start to last rep end
      int sessionDuration = 0;
      if (localRecords.isNotEmpty) {
        final firstRepStart = DateTime.parse(localRecords.first['started_at'] as String);
        final lastRepEnd = DateTime.parse(localRecords.last['completed_at'] as String);
        sessionDuration = lastRepEnd.difference(firstRepStart).inSeconds;
        debugPrint('⏱️ [SavePage] Actual session duration: $sessionDuration seconds (from ${localRecords.length} reps)');
      } else {
        debugPrint('⚠️ [SavePage] No breakdown records found - using 0 duration');
      }

      final sessionId = const Uuid().v4();
      final userId = ref.read(currentUserProvider)?.id ?? '';

      debugPrint('📊 [SavePage] Session summary: completedSets=$completedSets, completedReps=$completedReps, allRepsCompleted=$allRepsCompleted, duration=${sessionDuration}s');

      // Insert training_session record (PowerSync requires id for synced tables)
      await db.execute(
        '''
        INSERT INTO $trainingSessionTable
        (id, user_id, training_profile_snapshot,
         completed_sets, completed_reps, actual_duration_seconds, all_reps_completed,
         started_at, completed_at, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          sessionId,
          userId,
          jsonEncode(profile.toJson()),
          completedSets,
          completedReps,
          sessionDuration,
          allRepsCompleted ? 1 : 0,
          DateTime.now().toIso8601String(), // TODO: Use actual session start time
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
        ],
      );

      debugPrint('✅ [SavePage] Training session record inserted');

      debugPrint(
          '📋 [SavePage] Copying ${localRecords.length} breakdown records to synced table');

      // Insert each record with proper UUID and user_id (PowerSync requires id for synced tables)
      for (final record in localRecords) {
        await db.execute(
          '''
          INSERT INTO $trainingBreakdownTable
          (id, user_id, session_id, set_index, rep_index, actual_duration_seconds,
           actual_max_force, actual_avg_force, time_above_target_seconds,
           rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            const Uuid().v4(),
            userId,
            sessionId,
            record['set_index'],
            record['rep_index'],
            record['actual_duration_seconds'],
            record['actual_max_force'],
            record['actual_avg_force'],
            record['time_above_target_seconds'],
            record['rep_outcome'],
            record['temporal_blob_data'],
            record['started_at'],
            record['completed_at'],
            DateTime.now().toIso8601String(),
          ],
        );
      }

      debugPrint('✅ [SavePage] All breakdown records copied to synced table');

      // Clear local table
      await db.execute(
        'DELETE FROM $trainingBreakdownLocalTable WHERE session_temp_id = ?',
        [widget.sessionTempId],
      );

      debugPrint('🧹 [SavePage] Local breakdown records cleared');


      debugPrint(
          '✅ [SavePage] Session saved successfully! PowerSync will auto-upload.');

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Training session saved!')),
        );

        // Navigate back to home/training list
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      debugPrint('❌ [SavePage] Failed to save session: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save session: $e')),
        );
      }
    }
  }

  Future<void> _handleDiscard() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Session?'),
        content: const Text(
          'Are you sure you want to discard this training session? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try{
      debugPrint('🗑️ [SavePage] Discarding session...');

      // Delete all local data
      await db.execute(
        'DELETE FROM $trainingBreakdownLocalTable WHERE session_temp_id = ?',
        [widget.sessionTempId],
      );


      debugPrint('✅ [SavePage] Session discarded successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Training session discarded')),
        );

        // Navigate back to home/training list
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      debugPrint('❌ [SavePage] Failed to discard session: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to discard session: $e')),
        );
      }
    }
  }
}
