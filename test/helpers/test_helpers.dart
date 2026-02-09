import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:download_manager_demo/core/errors/exceptions.dart';

/// Registers fallback values for common types used in mocking
/// Call this in setUp() or setUpAll() of your tests
void registerFallbackValues() {
  // Register fallback values for common types
  registerFallbackValue(Uri());
  registerFallbackValue(Duration());
  registerFallbackValue(DateTime.now());
  registerFallbackValue(NetworkException(''));
  registerFallbackValue(ServerException(''));
  registerFallbackValue(TimeoutException(''));
  registerFallbackValue(PermissionException(''));
  registerFallbackValue(StorageException(''));
  registerFallbackValue(CacheException(''));
  registerFallbackValue(ParseException(''));
  registerFallbackValue(UnauthorizedException(''));
  registerFallbackValue(NotFoundException(''));
  registerFallbackValue(UnknownException(''));
}

/// Helper to create a test Dio instance
Dio createTestDio({String baseUrl = 'https://api.test.com'}) {
  return Dio(BaseOptions(baseUrl: baseUrl));
}

/// Helper to wait for async operations to complete
/// Useful when testing state changes that happen asynchronously
Future<void> waitForAsync({Duration delay = const Duration(milliseconds: 100)}) async {
  await Future.delayed(delay);
}

/// Helper to wait for multiple async operations
Future<void> waitForMultipleAsync({int count = 2}) async {
  for (int i = 0; i < count; i++) {
    await waitForAsync();
  }
}

/// Helper to create a mock DioException
DioException createMockDioException({
  DioExceptionType type = DioExceptionType.connectionTimeout,
  int? statusCode,
  String message = 'Test error',
  dynamic responseData,
}) {
  return DioException(
    requestOptions: RequestOptions(path: '/test'),
    type: type,
    response: statusCode != null
        ? Response(
            statusCode: statusCode,
            data: responseData,
            requestOptions: RequestOptions(path: '/test'),
          )
        : null,
    error: message,
  );
}

/// Helper to verify that a function throws a specific exception type
void expectThrows<T extends AppException>(
  Future<void> Function() function, {
  String? message,
  String? code,
}) {
  expect(
    () => function(),
    throwsA(
      predicate<AppException>(
        (e) {
          if (e is! T) return false;
          if (message != null && e.message != message) return false;
          if (code != null && e.code != code) return false;
          return true;
        },
      ),
    ),
  );
}

