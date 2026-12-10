import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/errors/failures.dart';
import 'package:forma_training/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:forma_training/features/profile/data/datasources/profile_picture_storage_datasource.dart';
import 'package:forma_training/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:forma_training/features/profile/data/models/user_profile_model.dart';
import 'package:forma_training/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:image_picker/image_picker.dart';

class _Local implements ProfileLocalDataSource {
  @override
  Future<UserProfileModel?> getProfile(String userId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _OfflineRemote implements ProfileRemoteDataSource {
  @override
  Future<UserProfileModel> getProfile(String userId) async =>
      throw const NetworkFailure('No connection', 'network_error');

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Storage implements ProfilePictureStorageDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// A profile that can't be read is reported as that failure, never as a
/// missing profile.
void main() {
  final repository = ProfileRepositoryImpl(
    remoteDataSource: _OfflineRemote(),
    localDataSource: _Local(),
    storageDataSource: _Storage(),
  );

  test('upload reports the real failure when the profile cannot be read',
      () async {
    final result = await repository.uploadProfilePicture(
        userId: 'u1', imageFile: XFile('x.png'));
    expect(result.isLeft, isTrue);
    expect(result.left.code, 'network_error');
  });

  test('delete reports the real failure when the profile cannot be read',
      () async {
    final result = await repository.deleteProfilePicture(
        userId: 'u1', currentImageUrl: null);
    expect(result.isLeft, isTrue);
    expect(result.left.code, 'network_error');
  });
}
