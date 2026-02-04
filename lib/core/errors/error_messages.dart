import 'exceptions.dart';

/// Provides user-friendly error messages and titles
class ErrorMessages {
  /// Gets user-friendly error message
  static String getMessage(AppException exception) {
    return switch (exception) {
      NetworkException() => 'No internet connection. Please check your network.',
      TimeoutException() => 'Request timed out. Please try again.',
      UnauthorizedException() => 'Authentication failed. Please check your settings.',
      NotFoundException() => 'The requested resource was not found.',
      ServerException() => 'Server error. Please try again later.',
      PermissionException() => 'Permission denied. Please grant required permissions.',
      StorageException() => 'Storage error. Please check available space.',
      CacheException() => 'Cache error occurred.',
      ParseException() => 'Data parsing error.',
      UnknownException() => 'An unexpected error occurred. Please try again.',
      _ => exception.message,
    };
  }
  
  /// Gets error title for UI display
  static String getTitle(AppException exception) {
    return switch (exception) {
      NetworkException() => 'Connection Error',
      TimeoutException() => 'Timeout',
      UnauthorizedException() => 'Authentication Error',
      NotFoundException() => 'Not Found',
      ServerException() => 'Server Error',
      PermissionException() => 'Permission Required',
      StorageException() => 'Storage Error',
      CacheException() => 'Cache Error',
      ParseException() => 'Parse Error',
      UnknownException() => 'Error',
      _ => 'Error',
    };
  }
  
  /// Gets icon for error type (for UI)
  static String getIcon(AppException exception) {
    return switch (exception) {
      NetworkException() => 'wifi_off',
      TimeoutException() => 'schedule',
      UnauthorizedException() => 'lock',
      NotFoundException() => 'search_off',
      ServerException() => 'error_outline',
      PermissionException() => 'block',
      StorageException() => 'storage',
      CacheException() => 'cached',
      ParseException() => 'code',
      UnknownException() => 'help_outline',
      _ => 'error_outline',
    };
  }
}

