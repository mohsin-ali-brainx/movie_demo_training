import 'package:dio/dio.dart';
import '../errors/exceptions.dart';
import '../errors/error_mapper.dart';
import 'response_parser.dart';
import 'result.dart';

/// Configuration for network call retry behavior
class RetryConfig {
  final int maxRetries;
  final Duration baseDelay;
  final bool Function(AppException)? shouldRetry;

  const RetryConfig({
    this.maxRetries = 2,
    this.baseDelay = const Duration(seconds: 2),
    this.shouldRetry,
  });

  /// Default retry logic: retry only on timeout or network errors
  bool defaultShouldRetry(AppException exception) {
    return exception is TimeoutException || exception is NetworkException;
  }
}

/// Base class for handling network API calls with error handling and retry logic
class NetworkCallHandler {
  /// Executes a network call with automatic error handling, retry logic, and parsing
  /// 
  /// [call] - The network call function to execute
  /// [fromJson] - Optional parser function (if provided, response will be parsed)
  /// [retryConfig] - Configuration for retry behavior
  /// [onRetry] - Optional callback when retry is attempted
  /// 
  /// Returns the result of the network call (parsed if fromJson provided)
  /// Throws AppException on failure
  static Future<T> execute<T>({
    required Future<dynamic> Function() call,
    T Function(Map<String, dynamic>)? fromJson,
    RetryConfig? retryConfig,
    void Function(int attempt, AppException error)? onRetry,
  }) async {
    final config = retryConfig ?? const RetryConfig();
    final shouldRetry = config.shouldRetry ?? config.defaultShouldRetry;
    
    int retryCount = 0;
    AppException? lastException;

    while (retryCount <= config.maxRetries) {
      try {
        // Execute the network call
        final response = await call();

        // Parse response if parser provided
        if (fromJson != null) {
          return ResponseParser.parse<T>(
            json: response,
            fromJson: fromJson,
          );
        }

        // Return raw response if no parser
        return response as T;
      } on DioException catch (e) {
        // Extract AppException from DioException if wrapped by interceptor
        if (e.error is AppException) {
          lastException = e.error as AppException;
        } else {
          lastException = ErrorMapper.mapDioException(e);
        }

        // Check if we should retry
        if (shouldRetry(lastException) && retryCount < config.maxRetries) {
          retryCount++;
          final delay = Duration(
            seconds: config.baseDelay.inSeconds * retryCount,
          );
          
          onRetry?.call(retryCount, lastException);
          await Future.delayed(delay);
          continue;
        }

        throw lastException;
      } on ParseException {
        // Don't retry on parse errors
        rethrow;
      } catch (e) {
        if (e is AppException) {
          lastException = e;
          
          if (shouldRetry(e) && retryCount < config.maxRetries) {
            retryCount++;
            final delay = Duration(
              seconds: config.baseDelay.inSeconds * retryCount,
            );
            
            onRetry?.call(retryCount, e);
            await Future.delayed(delay);
            continue;
          }
          
          rethrow;
        }
        
        lastException = ErrorMapper.mapGenericException(e);
        throw lastException;
      }
    }

    if (lastException != null) {
      throw lastException;
    }

    throw UnknownException('Network call failed after ${config.maxRetries} retries');
  }

  /// Executes a network call that returns a list
  /// 
  /// [call] - The network call function
  /// [fromJson] - Parser function for list items
  /// [listKey] - Optional key to extract list from response Map
  /// [retryConfig] - Retry configuration
  /// [onRetry] - Retry callback
  static Future<List<T>> executeList<T>({
    required Future<dynamic> Function() call,
    required T Function(Map<String, dynamic>) fromJson,
    String? listKey,
    RetryConfig? retryConfig,
    void Function(int attempt, AppException error)? onRetry,
  }) async {
    final config = retryConfig ?? const RetryConfig();
    final shouldRetry = config.shouldRetry ?? config.defaultShouldRetry;
    
    int retryCount = 0;
    AppException? lastException;

    while (retryCount <= config.maxRetries) {
      try {
        final response = await call();
        return ResponseParser.parseList<T>(
          json: response,
          fromJson: fromJson,
          listKey: listKey,
        );
      } on DioException catch (e) {
        if (e.error is AppException) {
          lastException = e.error as AppException;
        } else {
          lastException = ErrorMapper.mapDioException(e);
        }

        if (shouldRetry(lastException) && retryCount < config.maxRetries) {
          retryCount++;
          final delay = Duration(
            seconds: config.baseDelay.inSeconds * retryCount,
          );
          
          onRetry?.call(retryCount, lastException);
          await Future.delayed(delay);
          continue;
        }

        throw lastException;
      } on ParseException {
        rethrow;
      } catch (e) {
        if (e is AppException) {
          lastException = e;
          if (shouldRetry(e) && retryCount < config.maxRetries) {
            retryCount++;
            final delay = Duration(
              seconds: config.baseDelay.inSeconds * retryCount,
            );
            onRetry?.call(retryCount, e);
            await Future.delayed(delay);
            continue;
          }
          rethrow;
        }
        lastException = ErrorMapper.mapGenericException(e);
        throw lastException;
      }
    }

    if (lastException != null) {
      throw lastException;
    }

    throw UnknownException('Network call failed after ${config.maxRetries} retries');
  }

  /// Executes a network call and returns Result instead of throwing
  static Future<Result<T>> executeWithResult<T>({
    required Future<dynamic> Function() call,
    T Function(Map<String, dynamic>)? fromJson,
    RetryConfig? retryConfig,
    void Function(int attempt, AppException error)? onRetry,
  }) async {
    try {
      final data = await execute<T>(
        call: call,
        fromJson: fromJson,
        retryConfig: retryConfig,
        onRetry: onRetry,
      );
      return Success(data);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(ErrorMapper.mapGenericException(e));
    }
  }

  /// Executes a network call that returns a list and wraps it in Result
  static Future<Result<List<T>>> executeListWithResult<T>({
    required Future<dynamic> Function() call,
    required T Function(Map<String, dynamic>) fromJson,
    String? listKey,
    RetryConfig? retryConfig,
    void Function(int attempt, AppException error)? onRetry,
  }) async {
    try {
      final data = await executeList<T>(
        call: call,
        fromJson: fromJson,
        listKey: listKey,
        retryConfig: retryConfig,
        onRetry: onRetry,
      );
      return Success(data);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(ErrorMapper.mapGenericException(e));
    }
  }
}

