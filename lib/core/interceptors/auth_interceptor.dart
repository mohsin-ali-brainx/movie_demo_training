import 'package:dio/dio.dart';

/// Interceptor that adds Authorization header to requests
class AuthInterceptor extends Interceptor {
  final String apiKey;

  AuthInterceptor(this.apiKey);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add Authorization header to all requests
    options.headers['Authorization'] = apiKey;
    super.onRequest(options, handler);
  }
}

