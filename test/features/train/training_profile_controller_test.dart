import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/providers/first_sync_provider.dart';
import 'package:forma_training/core/utils/either.dart';
import 'package:forma_training/features/auth/presentation/providers/auth_providers.dart';
import 'package:forma_training/features/train/domain/entities/training_profile_entity.dart';
import 'package:forma_training/features/train/domain/entities/training_profiles_read.dart';
import 'package:forma_training/features/train/domain/entities/training_template_entity.dart';
import 'package:forma_training/features/train/domain/repositories/training_profile_repository.dart';
import 'package:forma_training/features/train/presentation/controllers/training_profile_controller.dart';
import 'package:forma_training/features/train/presentation/providers/training_profile_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'train_tab_fakes.dart';

class _Synced extends FirstSync {
  @override
  bool build() => true;
}

/// Answers each read only when the test completes it.
class _Repository implements TrainingProfileRepository {
  final reads = <Completer<Either<Failure, TrainingProfilesRead>>>[];

  @override
  Future<Either<Failure, TrainingProfilesRead>> getUserTrainingProfiles(
      String userId) {
    final read = Completer<Either<Failure, TrainingProfilesRead>>();
    reads.add(read);
    return read.future;
  }

  final deletes = <Completer<Either<Failure, void>>>[];

  @override
  Future<Either<Failure, void>> deleteTrainingProfile(String profileId) {
    final delete = Completer<Either<Failure, void>>();
    deletes.add(delete);
    return delete.future;
  }

  final creates = <Completer<Either<Failure, TrainingProfileEntity>>>[];

  @override
  Future<Either<Failure, TrainingProfileEntity>> createTrainingProfile(
      TrainingProfileEntity profile) {
    final create = Completer<Either<Failure, TrainingProfileEntity>>();
    creates.add(create);
    return create.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Either<Failure, TrainingProfilesRead> _workouts(
        List<TrainingProfileEntity> profiles) =>
    Right(TrainingProfilesRead(profiles: profiles, unreadableCount: 0));

void main() {
  late _Repository repository;
  late ProviderContainer container;
  final user = StateProvider<String?>((ref) => 'user-1');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = _Repository();
    container = ProviderContainer(overrides: [
      firstSyncProvider.overrideWith(_Synced.new),
      currentUserIdProvider.overrideWith((ref) => ref.watch(user)),
      trainingProfileRepositoryProvider.overrideWithValue(repository),
    ]);
    addTearDown(container.dispose);
  });

  TrainingProfileState state() =>
      container.read(trainingProfileControllerProvider);
  TrainingProfileController controller() =>
      container.read(trainingProfileControllerProvider.notifier);

  test('a loaded list stays on screen while it is read again', () async {
    final power = workoutFrom(TrainingTemplateEntity.power);

    final first = controller().loadProfiles('user-1');
    expect(state().isLoading, isTrue, reason: 'the first load shows loading');
    repository.reads.last.complete(_workouts([power]));
    await first;

    final again = controller().loadProfiles('user-1');
    expect(state().isLoading, isFalse);
    expect(state().profiles, [power]);
    repository.reads.last.complete(_workouts([power]));
    await again;
    expect(state().profiles, [power]);
  });

  test('the list is kept when nothing watches it (the tab is left)', () async {
    final power = workoutFrom(TrainingTemplateEntity.power);
    final load = controller().loadProfiles('user-1');
    repository.reads.last.complete(_workouts([power]));
    await load;

    await container.pump();
    expect(state().profiles, [power]);
    expect(state().hasLoaded, isTrue);
  });

  test("a load for the previous user never lands in the next user's list",
      () async {
    container.listen(trainingProfileControllerProvider, (_, __) {});
    final load = controller().loadProfiles('user-1');

    container.read(user.notifier).state = 'user-2';
    await container.pump();
    expect(state().profiles, isEmpty);

    repository.reads.first
        .complete(_workouts([workoutFrom(TrainingTemplateEntity.power)]));
    await load;
    expect(state().profiles, isEmpty);
    expect(state().hasLoaded, isFalse);
  });

  test("a save that ends after the user changed leaves the next user's list",
      () async {
    container.listen(trainingProfileControllerProvider, (_, __) {});
    final power = workoutFrom(TrainingTemplateEntity.power);
    final save = controller().createProfile(power);

    container.read(user.notifier).state = 'user-2';
    await container.pump();
    repository.creates.single.complete(Right(power));
    await save;

    expect(state().profiles, isEmpty);
    expect(state().isLoading, isFalse);
  });

  test('a reload does not end a save that is still running', () async {
    final power = workoutFrom(TrainingTemplateEntity.power);
    final load = controller().loadProfiles('user-1');
    repository.reads.last.complete(_workouts([power]));
    await load;

    final delete = controller().deleteProfile(power.id);
    final reload = controller().loadProfiles('user-1');
    repository.reads.last.complete(_workouts([power]));
    await reload;
    expect(state().isLoading, isTrue, reason: 'the delete is still running');

    repository.deletes.single.complete(const Right(null));
    await delete;
    expect(state().isLoading, isFalse);
    expect(state().profiles, isEmpty);
  });
}
