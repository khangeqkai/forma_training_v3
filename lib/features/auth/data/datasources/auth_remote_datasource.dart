import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/logger_service.dart';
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
    LoggerService.debug('AuthRemoteDataSource: Sending OTP to $email');
    try {
      await _supabaseClient.auth.signInWithOtp(email: email);
      LoggerService.info('AuthRemoteDataSource: OTP sent successfully to $email');
    } catch (e, stackTrace) {
      LoggerService.error('AuthRemoteDataSource: Failed to send OTP', e, stackTrace);
      rethrow;
    }
  }
  
  @override
  Future<UserModel> verifyOtp(String email, String otp) async {
    LoggerService.debug('AuthRemoteDataSource: Verifying OTP for $email');
    try {
      final response = await _supabaseClient.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.email,
      );
      
      if (response.user == null) {
        LoggerService.error('AuthRemoteDataSource: User is null after OTP verification');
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
      
      LoggerService.info('AuthRemoteDataSource: OTP verified successfully for $email');
      return userModel;
    } catch (e, stackTrace) {
      LoggerService.error('AuthRemoteDataSource: Failed to verify OTP', e, stackTrace);
      rethrow;
    }
  }
  
  @override
  Future<void> signOut() async {
    LoggerService.debug('AuthRemoteDataSource: Signing out user');
    try {
      // Use the PowerSync logout function which handles both Supabase signOut and database cleanup
      await powersync.logout();
      LoggerService.info('AuthRemoteDataSource: User signed out successfully');
    } catch (e, stackTrace) {
      LoggerService.error('AuthRemoteDataSource: Failed to sign out', e, stackTrace);
      rethrow;
    }
  }
  
  @override
  Future<UserModel?> getCurrentUser() async {
    LoggerService.debug('AuthRemoteDataSource: Getting current user');
    try {
      final user = _supabaseClient.auth.currentUser;
      
      if (user == null) {
        LoggerService.debug('AuthRemoteDataSource: No current user found');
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
      
      LoggerService.info('AuthRemoteDataSource: Current user retrieved successfully');
      return userModel;
    } catch (e, stackTrace) {
      LoggerService.error('AuthRemoteDataSource: Failed to get current user', e, stackTrace);
      rethrow;
    }
  }
}