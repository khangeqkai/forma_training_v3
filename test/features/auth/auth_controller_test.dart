import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/core/utils/either.dart';
import 'package:forma_training/features/auth/domain/entities/auth_state.dart';
import 'package:forma_training/features/auth/domain/entities/user_entity.dart';
import 'package:forma_training/features/auth/domain/repositories/auth_repository.dart';
import 'package:forma_training/features/auth/presentation/controllers/auth_controller.dart';
import 'package:forma_training/features/auth/presentation/providers/auth_providers.dart';
import 'package:forma_training/features/profile/presentation/controllers/onboarding_controller.dart';

/// Sign in, sign out and the OTP countdown keep the auth state consistent.
class _FakeAuthRepository implements AuthRepository {
  final sessionEndedController = StreamController<void>.broadcast();
  Either<Failure, UserEntity> verifyResult =
      const Right(UserEntity(id: 'user-a', email: 'a@example.com'));
  Completer<void>? verifyGate;
  int unsynced = 0;
  bool? lastDiscard;

  @override
  Future<Either<Failure, void>> sendOtp(String email) async => const Right(null);

  @override
  Future<Either<Failure, UserEntity>> verifyOtp(String email, String otp) async {
    await verifyGate?.future;
    return verifyResult;
  }

  @override
  Future<Either<Failure, void>> signOut(
      {required bool discardUnsyncedChanges}) async {
    lastDiscard = discardUnsyncedChanges;
    if (unsynced > 0 && !discardUnsyncedChanges) {
      return const Left(AuthFailure('changes waiting', 'unsynced_changes'));
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, int>> unsyncedChangeCount() async => Right(unsynced);

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async =>
      const Right(null);

  @override
  Stream<void> get sessionEnded => sessionEndedController.stream;
}

void main() {
  late _FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _FakeAuthRepository();
    container = ProviderContainer(overrides: [
      authRepositoryProvider.overrideWithValue(repository),
    ]);
    // Keep the auto-dispose providers the controller reads alive.
    container.listen(authControllerProvider, (_, __) {});
  });

  tearDown(() => container.dispose());

  AuthController auth() => container.read(authControllerProvider.notifier);
  AuthState state() => container.read(authControllerProvider);

  testWidgets('the OTP countdown does not undo a failed verification',
      (tester) async {
    await auth().sendOtp('a@example.com');
    expect(state().currentStep, AuthStep.otpVerification);

    repository.verifyResult =
        const Left(AuthFailure('Invalid code', 'invalid_otp'));
    await auth().verifyOtp('123456');
    final error = state().error;
    expect(error, isNotNull);
    expect(state().failedOtpAttempts, 1);

    await tester.pump(const Duration(seconds: 3));

    expect(state().error, error);
    expect(state().failedOtpAttempts, 1);
    expect(state().otpCountdown, 57);
    expect(state().canResendOtp, isFalse);

    await tester.pump(const Duration(seconds: 57));
    expect(state().otpCountdown, 0);
    expect(state().canResendOtp, isTrue);
  });

  testWidgets('the countdown does not sign a verified user back out',
      (tester) async {
    await auth().sendOtp('a@example.com');
    await auth().verifyOtp('123456');
    await tester.pump(const Duration(seconds: 2));

    expect(state().isAuthenticated, isTrue);
    expect(state().user?.id, 'user-a');
  });

  testWidgets('a session that ends outside the app signs the user out',
      (tester) async {
    await auth().sendOtp('a@example.com');
    await auth().verifyOtp('123456');
    expect(state().isAuthenticated, isTrue);

    repository.sessionEndedController.add(null);
    await tester.pump();

    expect(state().isAuthenticated, isFalse);
    expect(state().user, isNull);
  });

  testWidgets('a session check finding no session keeps a sign-in under way',
      (tester) async {
    await auth().sendOtp('a@example.com');
    expect(state().currentStep, AuthStep.otpVerification);

    // The app's resume check ends the session only when signed in; the
    // repository reports no session ending while nobody is signed in.
    repository.sessionEndedController.add(null);
    await tester.pump();

    expect(state().email, 'a@example.com');
    expect(state().currentStep, AuthStep.otpVerification);
    await tester.pump(const Duration(seconds: 60));
  });

  testWidgets('sign out with unsynced changes fails unless discarding',
      (tester) async {
    await auth().sendOtp('a@example.com');
    await auth().verifyOtp('123456');
    repository.unsynced = 3;

    expect(await auth().unsyncedChangeCount(), 3);

    await auth().signOut(discardUnsyncedChanges: false);
    expect(state().isAuthenticated, isTrue);
    expect(state().error, isNotNull);

    await auth().signOut(discardUnsyncedChanges: true);
    expect(repository.lastDiscard, isTrue);
    expect(state().isAuthenticated, isFalse);
  });

  testWidgets("a signed-out user's data does not reach the next user",
      (tester) async {
    container.listen(onboardingControllerProvider, (_, __) {});
    await auth().sendOtp('a@example.com');
    await auth().verifyOtp('123456');
    container
        .read(onboardingControllerProvider.notifier)
        .updateFullName('User A');
    expect(container.read(onboardingControllerProvider).fullName, 'User A');

    await auth().signOut(discardUnsyncedChanges: false);
    expect(container.read(currentUserIdProvider), isNull);
    expect(container.read(onboardingControllerProvider).fullName, isNot('User A'));

    repository.verifyResult =
        const Right(UserEntity(id: 'user-b', email: 'b@example.com'));
    await auth().sendOtp('b@example.com');
    await auth().verifyOtp('123456');
    expect(container.read(currentUserIdProvider), 'user-b');
    expect(container.read(onboardingControllerProvider).fullName, isNot('User A'));
    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('a slow verification is waited for, never reported as a timeout',
      (tester) async {
    await auth().sendOtp('a@example.com');
    // The sign-in finishes server-side whatever the app waits for, so the
    // app must end up signed in, not show an error for a code already used
    repository.verifyGate = Completer<void>();
    final verifying = auth().verifyOtp('123456');
    await tester.pump(const Duration(seconds: 45));
    expect(state().error, isNull);
    expect(state().isLoading, isTrue);

    repository.verifyGate!.complete();
    await verifying;
    expect(state().isAuthenticated, isTrue);
    expect(state().error, isNull);
    expect(state().failedOtpAttempts, 0);
    await tester.pump(const Duration(seconds: 61));
  });
  testWidgets('Back from a stalled verification frees the email step',
      (tester) async {
    await auth().sendOtp('a@example.com');
    repository.verifyGate = Completer<void>();
    repository.verifyResult =
        const Left(AuthFailure('Invalid code', 'invalid_otp'));
    final verifying = auth().verifyOtp('123456');
    expect(state().isLoading, isTrue);

    auth().resetToEmailInput();
    expect(state().isLoading, isFalse);
    expect(state().currentStep, AuthStep.emailInput);

    // The abandoned verify fails late: the email step is left alone
    repository.verifyGate!.complete();
    await verifying;
    expect(state().error, isNull);
    expect(state().isLoading, isFalse);
    expect(state().currentStep, AuthStep.emailInput);
    expect(state().failedOtpAttempts, 0);
    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('a verification abandoned by Back that succeeds signs in',
      (tester) async {
    await auth().sendOtp('a@example.com');
    repository.verifyGate = Completer<void>();
    final verifying = auth().verifyOtp('123456');

    auth().resetToEmailInput();
    repository.verifyGate!.complete();
    await verifying;

    expect(state().isAuthenticated, isTrue);
    expect(state().user?.id, 'user-a');
    await tester.pump(const Duration(seconds: 61));
  });
}
