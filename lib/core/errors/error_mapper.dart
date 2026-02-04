import 'package:dio/dio.dart';
import 'exceptions.dart';

/// Maps Dio exceptions and other errors to domain-specific exceptions
class ErrorMapper {
  /// Maps DioException to AppException
  static AppException mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException(
          'Connection timeout. Please check your internet connection.',
          code: 'TIMEOUT',
          originalError: error,
        );

      case DioExceptionType.badResponse:
        return _mapResponseError(error);

      case DioExceptionType.cancel:
        return NetworkException(
          'Request was cancelled',
          code: 'CANCELLED',
          originalError: error,
        );

      case DioExceptionType.connectionError:
        return NetworkException(
          'No internet connection. Please check your network settings.',
          code: 'NO_CONNECTION',
          originalError: error,
        );

      case DioExceptionType.badCertificate:
        return NetworkException(
          'SSL certificate error',
          code: 'SSL_ERROR',
          originalError: error,
        );

      case DioExceptionType.unknown:
        return UnknownException(
          'An unexpected error occurred',
          code: 'UNKNOWN',
          originalError: error,
        );
    }
  }

  /// Maps HTTP response errors to appropriate exceptions
  static AppException _mapResponseError(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = error.response?.data?['message'] as String? ??
        _getDefaultMessage(statusCode);

    switch (statusCode) {
      case 400:
        return ServerException(
          message,
          statusCode: statusCode,
          code: 'BAD_REQUEST',
          originalError: error,
        );
      case 401:
        return UnauthorizedException(
          'Authentication failed. Please check your API key.',
          code: 'UNAUTHORIZED',
          originalError: error,
        );
      case 403:
        return UnauthorizedException(
          'Access forbidden',
          code: 'FORBIDDEN',
          originalError: error,
        );
      case 404:
        return NotFoundException(
          'Resource not found',
          code: 'NOT_FOUND',
          originalError: error,
        );
      case 429:
        return ServerException(
          'Too many requests. Please try again later.',
          statusCode: statusCode,
          code: 'RATE_LIMIT',
          originalError: error,
        );
      case 500:
      case 502:
      case 503:
      case 504:
        return ServerException(
          'Server error. Please try again later.',
          statusCode: statusCode,
          code: 'SERVER_ERROR',
          originalError: error,
        );
      default:
        return ServerException(
          message,
          statusCode: statusCode,
          code: 'HTTP_ERROR',
          originalError: error,
        );
    }
  }

  /// Gets default error message based on status code
  static String _getDefaultMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 404:
        return 'Not found';
      case 500:
        return 'Internal server error';
      default:
        return 'An error occurred';
    }
  }

  /// Maps any exception to AppException
  static AppException mapGenericException(dynamic error) {
    if (error is AppException) {
      return error;
    }
    if (error is DioException) {
      return mapDioException(error);
    }
    return UnknownException(
      error.toString(),
      code: 'UNKNOWN',
      originalError: error,
    );
  }
}

