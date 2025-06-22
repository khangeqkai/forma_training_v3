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
  
  // Check if user has valid Supabase session
  final isSupabaseAuthenticated = supabaseSession != null;
  
  // During hot reload, prefer Supabase session state over local state
  // This prevents automatic sign-out when local state is reset
  if (isSupabaseAuthenticated) {
    // If Supabase has valid session but local state doesn't,
    // restore the authenticated state instead of signing out
    if (!authState.isAuthenticated && authState.user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Restore user from Supabase session
        final user = Supabase.instance.client.auth.currentUser;
        if (user != null) {
          ref.read(authControllerProvider.notifier).restoreAuthenticatedUser(user);
        }
      });
    }
    return true;
  }
  
  // Only sign out if user is null in Supabase but local state shows authenticated
  // This handles cases where user manually signs out from Supabase
  if (!isSupabaseAuthenticated && authState.isAuthenticated) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authControllerProvider.notifier).signOut();
    });
  }
  
  return isSupabaseAuthenticated;
}

@riverpod
UserEntity? currentUser(Ref ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.user;
}