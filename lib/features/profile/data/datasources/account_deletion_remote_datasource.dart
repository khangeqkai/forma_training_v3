import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AccountDeletionRemoteDataSource {
  Future<void> deleteAccount();
}

class AccountDeletionRemoteDataSourceImpl implements AccountDeletionRemoteDataSource {
  const AccountDeletionRemoteDataSourceImpl(this._supabaseClient);
  
  final SupabaseClient _supabaseClient;

  @override
  Future<void> deleteAccount() async {
    // Get current user ID to ensure we're authenticated
    final user = _supabaseClient.auth.currentUser;
    if (user == null) {
      throw const AuthException('User must be authenticated to delete account');
    }

    // Call the secure Supabase RPC function (no parameters needed)
    // The function uses auth.uid() internally for security
    await _supabaseClient.rpc('delete_user_account');
  }
}