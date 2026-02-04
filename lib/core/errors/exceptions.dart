/// Base exception class for all application exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => message;
}

/// Network-related exceptions
class NetworkException extends AppException {
  NetworkException(super.message, {super.code, super.originalError});
}

class ServerException extends AppException {
  final int? statusCode;
  ServerException(super.message, {this.statusCode, super.code, super.originalError});
}

class TimeoutException extends AppException {
  TimeoutException(super.message, {super.code, super.originalError});
}

class UnauthorizedException extends AppException {
  UnauthorizedException(super.message, {super.code, super.originalError});
}

class NotFoundException extends AppException {
  NotFoundException(super.message, {super.code, super.originalError});
}

/// Data-related exceptions
class CacheException extends AppException {
  CacheException(super.message, {super.code, super.originalError});
}

class ParseException extends AppException {
  ParseException(super.message, {super.code, super.originalError});
}

/// Permission-related exceptions
class PermissionException extends AppException {
  PermissionException(super.message, {super.code, super.originalError});
}

/// Storage-related exceptions
class StorageException extends AppException {
  StorageException(super.message, {super.code, super.originalError});
}

/// Unknown exception for unhandled errors
class UnknownException extends AppException {
  UnknownException(super.message, {super.code, super.originalError});
}

