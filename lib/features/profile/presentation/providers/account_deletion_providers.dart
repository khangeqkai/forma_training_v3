import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/datasources/account_deletion_remote_datasource.dart';
import '../../data/repositories/account_deletion_repository_impl.dart';
import '../../domain/repositories/account_deletion_repository.dart';

part 'account_deletion_providers.g.dart';

@Riverpod(keepAlive: true)
AccountDeletionRemoteDataSource accountDeletionRemoteDataSource(Ref ref) {
  return AccountDeletionRemoteDataSourceImpl(Supabase.instance.client);
}

@Riverpod(keepAlive: true)
AccountDeletionRepository accountDeletionRepository(Ref ref) {
  final remoteDataSource = ref.read(accountDeletionRemoteDataSourceProvider);
  return AccountDeletionRepositoryImpl(remoteDataSource);
}