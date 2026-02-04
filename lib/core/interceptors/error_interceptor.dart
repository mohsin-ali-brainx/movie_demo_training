import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../errors/error_mapper.dart';
import '../errors/exceptions.dart';

/// Interceptor that maps Dio exceptions to domain exceptions
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final appException = ErrorMapper.mapDioException(err);
    
    // Log error for debugging
    _logError(appException, err);
    
    // Re-throw as domain exception wrapped in DioException
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: appException,
        type: err.type,
        response: err.response,
      ),
    );
  }

  void _logError(AppException exception, DioException originalError) {
    debugPrint(' Error: ${exception.message}');
    debugPrint('   Code: ${exception.code}');
    if (originalError.response != null) {
      debugPrint('   Status: ${originalError.response?.statusCode}');
      debugPrint('   URL: ${originalError.requestOptions.uri}');
    }
    if (originalError.error != null) {
      debugPrint('   Original Error: ${originalError.error}');
    }
  }
}

