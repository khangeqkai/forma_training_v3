import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/authenticate_device_usecase.dart';
import '../../domain/usecases/get_authentication_status_usecase.dart';
import '../../domain/usecases/manage_authentication_session_usecase.dart';
import '../../domain/usecases/validate_authentication_usecase.dart';
import '../../domain/repositories/authentication_repository.dart';
import '../../data/repositories/authentication_repository_impl.dart';
import '../../data/datasources/ble_security_datasource.dart';

part 'authentication_providers.g.dart';

/// Provider for BLE security data source
@riverpod
BleSecurityDataSource bleSecurityDataSource(Ref ref) {
  return BleSecurityDataSourceImpl();
}

/// Provider for authentication repository
@riverpod
AuthenticationRepository authenticationRepository(Ref ref) {
  final securityDataSource = ref.watch(bleSecurityDataSourceProvider);
  return AuthenticationRepositoryImpl(securityDataSource: securityDataSource);
}

/// Provider for authenticate device use case
@riverpod
AuthenticateDeviceUsecase authenticateDeviceUsecase(Ref ref) {
  final repository = ref.watch(authenticationRepositoryProvider);
  return AuthenticateDeviceUsecase(repository);
}

/// Provider for get authentication status use case
@riverpod
GetAuthenticationStatusUsecase getAuthenticationStatusUsecase(Ref ref) {
  final repository = ref.watch(authenticationRepositoryProvider);
  return GetAuthenticationStatusUsecase(repository);
}

/// Provider for manage authentication session use case
@riverpod
ManageAuthenticationSessionUsecase manageAuthenticationSessionUsecase(Ref ref) {
  final repository = ref.watch(authenticationRepositoryProvider);
  return ManageAuthenticationSessionUsecase(repository);
}

/// Provider for validate authentication use case
@riverpod
ValidateAuthenticationUsecase validateAuthenticationUsecase(Ref ref) {
  final repository = ref.watch(authenticationRepositoryProvider);
  return ValidateAuthenticationUsecase(repository);
}