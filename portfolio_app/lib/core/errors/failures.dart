/// Base class for all domain failures.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class BiometricFailure extends Failure {
  const BiometricFailure(super.message);
}

final class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

final class NotificationFailure extends Failure {
  const NotificationFailure(super.message);
}
