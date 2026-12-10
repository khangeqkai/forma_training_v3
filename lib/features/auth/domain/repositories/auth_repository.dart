import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, void>> sendOtp(String email);
  Future<Either<Failure, UserEntity>> verifyOtp(String email, String otp);

  /// Signs out and clears this device's local data. Fails with code
  /// `unsynced_changes` when changes are still waiting to upload, unless
  /// [discardUnsyncedChanges] is true.
  Future<Either<Failure, void>> signOut({required bool discardUnsyncedChanges});

  /// Number of local changes not yet uploaded.
  Future<Either<Failure, int>> unsyncedChangeCount();

  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Emits when the session ends outside the app's own sign out, e.g. the
  /// refresh token was revoked or expired.
  Stream<void> get sessionEnded;
}