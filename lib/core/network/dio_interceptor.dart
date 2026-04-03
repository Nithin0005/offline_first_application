import 'dart:math';
import 'package:dio/dio.dart';

/// Simulates random 30% failure – only active in DEBUG mode.
/// Uses a flag so it can be easily disabled without removing code.
class RandomFailureInterceptor extends Interceptor {
  final double failureProbability;
  final bool enabled;

  RandomFailureInterceptor({
    this.failureProbability = 0.3,
    this.enabled = false, // OFF by default so movies load normally
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled && Random().nextDouble() < failureProbability) {
      return handler.reject(
        DioException(
          requestOptions: options,
          error: 'Random Failure (30% Chance Test)',
          type: DioExceptionType.unknown,
        ),
      );
    }
    return super.onRequest(options, handler);
  }
}

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  final Duration retryInterval;

  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.retryInterval = const Duration(seconds: 1),
  });

  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
    final extra = err.requestOptions.extra;
    int retryCount = extra['retry_count'] ?? 0;

    if (retryCount < maxRetries && _shouldRetry(err)) {
      retryCount++;
      extra['retry_count'] = retryCount;

      // Exponential backoff: 1s, 2s, 4s
      final delay = retryInterval * pow(2, retryCount - 1);
      await Future.delayed(delay);

      try {
        final response = await dio.request(
          err.requestOptions.path,
          data: err.requestOptions.data,
          queryParameters: err.requestOptions.queryParameters,
          options: Options(
            method: err.requestOptions.method,
            headers: err.requestOptions.headers,
            extra: extra,
          ),
        );
        return handler.resolve(response);
      } on DioException catch (e) {
        return super.onError(e, handler);
      }
    }
    return super.onError(err, handler);
  }

  bool _shouldRetry(DioException err) {
    // Retry on network errors and timeouts – not on 4xx/5xx
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.unknown;
  }
}
