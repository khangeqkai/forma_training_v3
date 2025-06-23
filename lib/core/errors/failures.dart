abstract class Failure {
  const Failure(this.message, this.code);
  final String message;
  final String code;
  
  @override
  String toString() => 'Failure(message: $message, code: $code)';
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;
  
  @override
  int get hashCode => message.hashCode ^ code.hashCode;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, super.code);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, super.code);
}

class DeviceFailure extends Failure {
  const DeviceFailure(super.message, super.code);
}

class ProfileFailure extends Failure {
  const ProfileFailure(super.message, super.code);
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, super.code);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, super.code);
}

class StorageFailure extends Failure {
  const StorageFailure(super.message, super.code);
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message, super.code);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure(super.message, super.code);
}