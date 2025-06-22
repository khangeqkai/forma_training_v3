abstract class Failure {
  const Failure(this.message, this.code);
  final String message;
  final String code;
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