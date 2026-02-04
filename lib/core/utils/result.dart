import '../errors/exceptions.dart';

/// Result pattern for handling success and failure states
sealed class Result<T> {
  const Result();
}

/// Success result containing data
class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

/// Failure result containing an exception
class Failure<T> extends Result<T> {
  final AppException error;
  const Failure(this.error);
}

/// Extension methods for Result
extension ResultExtension<T> on Result<T> {
  /// Returns true if result is success
  bool get isSuccess => this is Success<T>;
  
  /// Returns true if result is failure
  bool get isFailure => this is Failure<T>;
  
  /// Gets data if success, null otherwise
  T? get dataOrNull => isSuccess ? (this as Success<T>).data : null;
  
  /// Gets error if failure, null otherwise
  AppException? get errorOrNull => isFailure ? (this as Failure<T>).error : null;
  
  /// Maps success value to another type
  Result<R> map<R>(R Function(T) mapper) {
    return switch (this) {
      Success(data: final data) => Success(mapper(data)),
      Failure(error: final error) => Failure(error),
    };
  }
  
  /// Maps success value asynchronously
  Future<Result<R>> mapAsync<R>(Future<R> Function(T) mapper) async {
    return switch (this) {
      Success(data: final data) => Success(await mapper(data)),
      Failure(error: final error) => Failure(error),
    };
  }
  
  /// Executes function if success
  Result<T> onSuccess(void Function(T) action) {
    if (isSuccess) {
      action((this as Success<T>).data);
    }
    return this;
  }
  
  /// Executes function if failure
  Result<T> onFailure(void Function(AppException) action) {
    if (isFailure) {
      action((this as Failure<T>).error);
    }
    return this;
  }
}

