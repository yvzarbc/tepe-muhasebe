class AppException implements Exception {
  final String message;
  final String? details;
  const AppException(this.message, [this.details]);
  @override
  String toString() => details == null ? message : '$message ($details)';
}

class LocalDatabaseException extends AppException {
  const LocalDatabaseException(super.message, [super.details]);
}

class CloudSyncException extends AppException {
  const CloudSyncException(super.message, [super.details]);
}

class ValidationException extends AppException {
  const ValidationException(super.message, [super.details]);
}
