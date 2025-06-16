import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../controllers/auth_controller.dart';

part 'auth_providers.g.dart';

@riverpod
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  return AuthRemoteDataSourceImpl(Supabase.instance.client);
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(ref.read(authRemoteDataSourceProvider));
}

@riverpod
bool isAuthenticated(Ref ref) {
  final authState = ref.watch(authControllerProvider);
  final supabaseSession = Supabase.instance.client.auth.currentSession;
  
  // Ensure consistency between local state and Supabase session
  final isSupabaseAuthenticated = supabaseSession != null;
  
  // If there's a mismatch, reset local state to match Supabase
  if (authState.isAuthenticated != isSupabaseAuthenticated) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isSupabaseAuthenticated) {
        // Should not happen in OTP flow, but handle gracefully
        ref.read(authControllerProvider.notifier).signOut();
      } else {
        // Clear local auth state if Supabase session is null
        ref.read(authControllerProvider.notifier).signOut();
      }
    });
  }
  
  return isSupabaseAuthenticated && authState.isAuthenticated;
}

@riverpod
UserEntity? currentUser(Ref ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.user;
}