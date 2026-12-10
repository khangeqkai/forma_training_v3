import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/utils/either.dart';
import 'package:forma_training/features/device/domain/repositories/firmware_repository.dart';
import 'package:forma_training/features/device/domain/usecases/abort_ota_update_usecase.dart';
import 'package:forma_training/features/device/presentation/controllers/ota_controller.dart';
import 'package:forma_training/features/device/presentation/providers/ota_providers.dart';

class _FakeAbort implements AbortOtaUpdateUseCase {
  _FakeAbort(this.result);
  final Either<Failure, void> result;

  @override
  FirmwareRepository get repository => throw UnimplementedError();

  @override
  Future<Either<Failure, void>> call() async => result;
}

ProviderContainer _container(Either<Failure, void> result) {
  final container = ProviderContainer(overrides: [
    abortOtaUpdateUseCaseProvider.overrideWithValue(_FakeAbort(result)),
  ]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('a failed abort write is a failure, not a cancel', () async {
    final container = _container(
        const Left(DeviceFailure('write failed', 'write_failed')));
    final controller = container.read(otaControllerProvider.notifier);
    // ignore: invalid_use_of_protected_member
    controller.state = controller.state.copyWith(isOtaInProgress: true);

    await controller.abortOtaUpdate();

    final state = container.read(otaControllerProvider);
    expect(state.hasError, isTrue);
    expect(state.error, contains('write failed'));
    expect(state.isOtaInProgress, isFalse);
    expect(state.currentSession?.isAborted ?? false, isFalse);
  });

  test('a successful abort ends the update as cancelled', () async {
    final container = _container(const Right(null));
    final controller = container.read(otaControllerProvider.notifier);
    // ignore: invalid_use_of_protected_member
    controller.state = controller.state.copyWith(isOtaInProgress: true);

    await controller.abortOtaUpdate();

    final state = container.read(otaControllerProvider);
    expect(state.hasError, isFalse);
    expect(state.isOtaInProgress, isFalse);
  });

  test('dismissing a finished update clears its error', () {
    final container = _container(const Right(null));
    final controller = container.read(otaControllerProvider.notifier);
    // ignore: invalid_use_of_protected_member
    controller.state = controller.state.copyWith(error: 'boom');

    controller.dismissFinishedSession();

    expect(container.read(otaControllerProvider).hasError, isFalse);
  });
}
