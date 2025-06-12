import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/auth_state.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);
  final AuthRemoteDataSource _remoteDataSource;
  
  final StreamController<AuthState> _authStateController = StreamController<AuthState>.broadcast();
  
  @override
  Stream<AuthState> get authStateStream => _authStateController.stream;
  
  @override
  Future<Either<Failure, void>> sendOtp(String email) async {
    LoggerService.info('AuthRepository: Sending OTP to $email');
    try {
      await _remoteDataSource.sendOtp(email);
      LoggerService.info('AuthRepository: OTP sent successfully');
      return const Right(null);
    } on AuthException catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Auth error occurred', e, stackTrace);
      return Left(AuthFailure(e.message, e.statusCode ?? 'unknown'));
    } catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Unexpected error occurred', e, stackTrace);
      return const Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }
  
  @override
  Future<Either<Failure, UserEntity>> verifyOtp(String email, String otp) async {
    LoggerService.info('AuthRepository: Verifying OTP for $email');
    try {
      final userModel = await _remoteDataSource.verifyOtp(email, otp);
      final userEntity = userModel.toEntity();
      LoggerService.info('AuthRepository: OTP verified successfully');
      
      // Update auth state stream
      _authStateController.add(const AuthState(
        isAuthenticated: true,
        currentStep: AuthStep.authenticated,
      ));
      
      return Right(userEntity);
    } on AuthException catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Auth error during OTP verification', e, stackTrace);
      return Left(AuthFailure(e.message, e.statusCode ?? 'unknown'));
    } catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Unexpected error during OTP verification', e, stackTrace);
      return const Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }
  
  @override
  Future<Either<Failure, void>> signOut() async {
    LoggerService.info('AuthRepository: Signing out user');
    try {
      await _remoteDataSource.signOut();
      LoggerService.info('AuthRepository: User signed out successfully');
      
      // Update auth state stream
      _authStateController.add(const AuthState(
        isAuthenticated: false,
        currentStep: AuthStep.emailInput,
      ));
      
      return const Right(null);
    } on AuthException catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Auth error during sign out', e, stackTrace);
      return Left(AuthFailure(e.message, e.statusCode ?? 'unknown'));
    } catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Unexpected error during sign out', e, stackTrace);
      return const Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }
  
  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    LoggerService.info('AuthRepository: Getting current user');
    try {
      final userModel = await _remoteDataSource.getCurrentUser();
      if (userModel == null) {
        LoggerService.debug('AuthRepository: No current user found');
        return const Right(null);
      }
      
      final userEntity = userModel.toEntity();
      LoggerService.info('AuthRepository: Current user retrieved successfully');
      return Right(userEntity);
    } on AuthException catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Auth error getting current user', e, stackTrace);
      return Left(AuthFailure(e.message, e.statusCode ?? 'unknown'));
    } catch (e, stackTrace) {
      LoggerService.error('AuthRepository: Unexpected error getting current user', e, stackTrace);
      return const Left(AuthFailure('An unexpected error occurred', 'unknown'));
    }
  }
}