import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../../domain/repositories/account_deletion_repository.dart';
import '../datasources/account_deletion_remote_datasource.dart';

class AccountDeletionRepositoryImpl implements AccountDeletionRepository {
  const AccountDeletionRepositoryImpl(this._remoteDataSource);
  
  final AccountDeletionRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await _remoteDataSource.deleteAccount();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, _mapSupabaseErrorCode(e.message)));
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message, 'delete_photo_failed'));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message, e.code ?? 'unknown'));
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete account: ${e.toString()}', 'unknown'));
    }
  }

  String _mapSupabaseErrorCode(String message) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('user must be authenticated') ||
        lowerMessage.contains('not authenticated') ||
        lowerMessage.contains('invalid session')) {
      return 'unauthenticated';
    }

    if (lowerMessage.contains('permission denied') ||
        lowerMessage.contains('insufficient privileges')) {
      return 'permission_denied';
    }

    if (lowerMessage.contains('function') && 
        lowerMessage.contains('does not exist')) {
      return 'function_not_found';
    }

    return 'unknown';
  }
}