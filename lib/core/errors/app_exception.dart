sealed class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

final class WakeLockException extends AppException {
  const WakeLockException(super.message, [super.cause]);
}

final class StorageException extends AppException {
  const StorageException(super.message, [super.cause]);
}

final class PlatformIntegrationException extends AppException {
  const PlatformIntegrationException(super.message, [super.cause]);
}
