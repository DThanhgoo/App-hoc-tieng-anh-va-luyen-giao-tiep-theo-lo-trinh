import 'package:dio/dio.dart';

typedef TokenSupplier = Future<String?> Function();
typedef OnUnauthorizedCallback = void Function();

class AuthInterceptor extends Interceptor {
  final TokenSupplier tokenSupplier;
  final OnUnauthorizedCallback? onUnauthorized;

  AuthInterceptor({required this.tokenSupplier, this.onUnauthorized});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await tokenSupplier();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        options.headers.remove('Authorization');
      }
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          message: 'Không thể xác thực phiên đăng nhập.',
        ),
      );
      return;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      onUnauthorized?.call();
    }
    handler.next(err);
  }
}
