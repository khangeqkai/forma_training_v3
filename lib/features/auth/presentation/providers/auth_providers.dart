import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/infrastructure_providers.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../controllers/auth_controller.dart';

part 'auth_providers.g.dart';

@riverpod
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  return AuthRemoteDataSourceImpl(supabaseClient);
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(ref.read(authRemoteDataSourceProvider));
}

@riverpod
bool isAuthenticated(Ref ref) {
  final authState = ref.watch(authControllerProvider);
  
  // Simply return the local auth state - no API calls here
  // Session restoration is handled separately in app initialization
  return authState.isAuthenticated;
}

@riverpod
UserEntity? currentUser(Ref ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.user;
}

/// Id of the signed-in user, or null.
///
/// Every provider that keeps one user's data watches this in `build`, so a
/// sign out, a session that ends, or a different user signing in rebuilds it
/// empty. Nothing has to remember to reset it.
@Riverpod(keepAlive: true)
String? currentUserId(Ref ref) =>
    ref.watch(authControllerProvider.select((state) => state.user?.id));