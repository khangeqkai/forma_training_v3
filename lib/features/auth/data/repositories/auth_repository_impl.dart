import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../../../../powersync.dart' show UnsyncedChangesException, OtherAccountHasUnsyncedChanges;
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);
  final AuthRemoteDataSource _remoteDataSource;

  @override
  Stream<void> get sessionEnded => _remoteDataSource.sessionEnded;

  @override
  Future<Either<Failure, void>> sendOtp(String email) async {
    try {
      await _remoteDataSource.sendOtp(email);
      return const Right(null);
    } on AuthException catch (e) {
      final errorCode = _mapSupabaseErrorCode(e.message, e.statusCode);
      return Left(AuthFailure(e.message, errorCode));
    } catch (e) {
      return const Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp(
      String email, String otp) async {
    try {
      final userModel = await _remoteDataSource.verifyOtp(email, otp);
      return Right(userModel.toEntity());
    } on OtherAccountHasUnsyncedChanges catch (e) {
      return Left(AuthFailure(e.message, 'other_account_unsynced'));
    } on AuthException catch (e) {
      final errorCode = _mapSupabaseErrorCode(e.message, e.statusCode);
      return Left(AuthFailure(e.message, errorCode));
    } catch (e) {
      return const Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut(
      {required bool discardUnsyncedChanges}) async {
    try {
      await _remoteDataSource.signOut(
          discardUnsyncedChanges: discardUnsyncedChanges);
      return const Right(null);
    } on UnsyncedChangesException catch (e) {
      return Left(AuthFailure(
        '${e.count} changes have not uploaded yet',
        'unsynced_changes',
      ));
    } on AuthException catch (e) {
      final errorCode = _mapSupabaseErrorCode(e.message, e.statusCode);
      return Left(AuthFailure(e.message, errorCode));
    } catch (e) {
      return const Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }

  @override
  Future<Either<Failure, int>> unsyncedChangeCount() async {
    try {
      return Right(await _remoteDataSource.unsyncedChangeCount());
    } catch (e) {
      return Left(DatabaseFailure(
        'Could not check for changes waiting to upload: $e',
        'unsynced_count_failed',
      ));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final userModel = await _remoteDataSource.getCurrentUser();
      if (userModel == null) {
        return const Right(null);
      }

      final userEntity = userModel.toEntity();
      return Right(userEntity);
    } on AuthException catch (e) {
      final errorCode = _mapSupabaseErrorCode(e.message, e.statusCode);
      return Left(AuthFailure(e.message, errorCode));
    } catch (e) {
      return const Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }

  String _mapSupabaseErrorCode(String message, String? statusCode) {
    final lowerMessage = message.toLowerCase();

    // Email validation errors - expanded patterns
    if (lowerMessage.contains('invalid email') ||
        lowerMessage.contains('email not valid') ||
        lowerMessage.contains('email address invalid') ||
        lowerMessage.contains('email validation failed') ||
        lowerMessage.contains('malformed email') ||
        lowerMessage.contains('invalid email format') ||
        lowerMessage.contains('email format invalid') ||
        lowerMessage.contains('email address is invalid') ||
        lowerMessage.contains('please enter a valid email') ||
        lowerMessage.contains('invalid email address') ||
        lowerMessage.contains('email must be a valid email') ||
        lowerMessage.contains('email is not valid') ||
        lowerMessage.contains('email validation error') ||
        lowerMessage.contains('invalid email address format') ||
        lowerMessage.contains('email format is invalid') ||
        lowerMessage.contains('unable to validate email address') ||
        lowerMessage.contains('invalid format')) {
      return 'email_address_invalid';
    }

    // Rate limiting errors
    if (lowerMessage.contains('too many requests') ||
        lowerMessage.contains('rate limit') ||
        statusCode == '429') {
      if (lowerMessage.contains('email')) {
        return 'email_rate_limit_exceeded';
      }
      return 'too_many_requests';
    }

    // OTP specific errors
    if (lowerMessage.contains('invalid otp') ||
        lowerMessage.contains('invalid token') ||
        lowerMessage.contains('otp not found') ||
        lowerMessage.contains('token not found')) {
      return 'invalid_otp';
    }

    // Handle the ambiguous "Token has expired or is invalid" message FIRST
    // Must check this before the more general "token has expired" pattern
    if (lowerMessage.contains('has expired or is invalid')) {
      // For this specific Supabase message, treat as invalid OTP (more common case)
      // since expired tokens usually have more specific error messages
      return 'invalid_otp';
    }

    if (lowerMessage.contains('expired otp') ||
        lowerMessage.contains('expired token') ||
        lowerMessage.contains('otp expired') ||
        lowerMessage.contains('token expired') ||
        lowerMessage.contains('token has expired')) {
      return 'otp_expired';
    }

    if (lowerMessage.contains('otp already used') ||
        lowerMessage.contains('token already used') ||
        lowerMessage.contains('already been used')) {
      return 'otp_used';
    }

    // Account status errors
    if (lowerMessage.contains('email not confirmed') ||
        lowerMessage.contains('email confirmation')) {
      return 'email_not_confirmed';
    }

    if (lowerMessage.contains('user disabled') ||
        lowerMessage.contains('account disabled') ||
        lowerMessage.contains('account locked')) {
      return 'account_locked';
    }

    if (lowerMessage.contains('signup disabled') ||
        lowerMessage.contains('registration disabled')) {
      return 'signup_disabled';
    }

    // Network and server errors
    if (lowerMessage.contains('network error') ||
        lowerMessage.contains('connection failed') ||
        lowerMessage.contains('no internet')) {
      return 'network_error';
    }

    if (lowerMessage.contains('timeout') ||
        lowerMessage.contains('request timeout')) {
      return 'timeout';
    }

    if (lowerMessage.contains('server error') ||
        lowerMessage.contains('internal error') ||
        statusCode == '500' ||
        statusCode == '502' ||
        statusCode == '503') {
      return 'server_error';
    }

    if (lowerMessage.contains('service unavailable') || statusCode == '503') {
      return 'service_unavailable';
    }

    // Email delivery issues
    if (lowerMessage.contains('email delivery failed') ||
        lowerMessage.contains('failed to send email') ||
        lowerMessage.contains('email send failed')) {
      return 'email_delivery_failed';
    }

    // Session errors
    if (lowerMessage.contains('session expired') ||
        lowerMessage.contains('invalid session') ||
        lowerMessage.contains('session not found')) {
      return 'session_expired';
    }

    // Default to status code or unknown
    return statusCode ?? 'unknown';
  }
}
