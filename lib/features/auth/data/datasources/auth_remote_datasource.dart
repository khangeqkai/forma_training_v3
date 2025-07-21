import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../../../../powersync.dart' as powersync;

abstract class AuthRemoteDataSource {
  Future<void> sendOtp(String email);
  Future<UserModel> verifyOtp(String email, String otp);
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._supabaseClient);
  final SupabaseClient _supabaseClient;
  
  @override
  Future<void> sendOtp(String email) async {
    await _supabaseClient.auth.signInWithOtp(email: email);
  }
  
  @override
  Future<UserModel> verifyOtp(String email, String otp) async {
    final response = await _supabaseClient.auth.verifyOTP(
      email: email,
      token: otp,
      type: OtpType.email,
    );
    
    if (response.user == null) {
      throw const AuthException('Verification failed');
    }
    
    final userModel = UserModel(
      id: response.user!.id,
      email: response.user!.email!,
      phone: response.user!.phone,
      emailConfirmedAt: response.user!.emailConfirmedAt != null 
          ? DateTime.tryParse(response.user!.emailConfirmedAt!) 
          : null,
      lastSignInAt: response.user!.lastSignInAt != null 
          ? DateTime.tryParse(response.user!.lastSignInAt!) 
          : null,
    );
    
    return userModel;
  }
  
  @override
  Future<void> signOut() async {
    // Use the PowerSync logout function which handles both Supabase signOut and database cleanup
    await powersync.logout();
  }
  
  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _supabaseClient.auth.currentUser;
    
    if (user == null) {
      return null;
    }
    
    final userModel = UserModel(
      id: user.id,
      email: user.email!,
      phone: user.phone,
      emailConfirmedAt: user.emailConfirmedAt != null 
          ? DateTime.tryParse(user.emailConfirmedAt!) 
          : null,
      lastSignInAt: user.lastSignInAt != null 
          ? DateTime.tryParse(user.lastSignInAt!) 
          : null,
    );
    
    return userModel;
  }
}