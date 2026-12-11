import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AccountDeletionRemoteDataSource {
  Future<void> deleteAccount();
}

class AccountDeletionRemoteDataSourceImpl implements AccountDeletionRemoteDataSource {
  const AccountDeletionRemoteDataSourceImpl(this._supabaseClient);
  
  final SupabaseClient _supabaseClient;

  /// Where the app stores the photo: profile_pictures/<user id>_profile
  /// (see ProfilePictureStorageDataSource).
  static const String _profilePictureBucket = 'profile-pictures';

  @override
  Future<void> deleteAccount() async {
    // Get current user ID to ensure we're authenticated
    final user = _supabaseClient.auth.currentUser;
    if (user == null) {
      throw const AuthException('User must be authenticated to delete account');
    }

    // The photo first: the bucket is public, so a photo left behind would
    // stay reachable at its link after the account is gone. Removing a file
    // that isn't there succeeds, so this is safe for users with no photo and
    // on a retry. If it fails, the account is not deleted either.
    await _supabaseClient.storage
        .from(_profilePictureBucket)
        .remove(['profile_pictures/${user.id}_profile']);

    // The database function deletes the auth user (auth.uid()); every table
    // cascades from it.
    await _supabaseClient.rpc('delete_user_account');
  }
}