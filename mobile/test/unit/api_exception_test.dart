import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/core/network/api_exception.dart';

void main() {
  group('ApiException Tests', () {
    test('connectionTimeout converts to TIMEOUT ApiException', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final exception = ApiException.fromDioException(dioError);
      expect(exception.code, 'TIMEOUT');
      expect(exception.message, contains('Kết nối máy chủ quá thời gian'));
    });

    test('connectionError converts to NETWORK_ERROR ApiException', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final exception = ApiException.fromDioException(dioError);
      expect(exception.code, 'NETWORK_ERROR');
      expect(exception.message, contains('Không thể kết nối mạng'));
    });

    test(
      'badResponse with structured JSON parses code, message, and fieldErrors',
      () {
        final response = Response(
          requestOptions: RequestOptions(path: '/me'),
          statusCode: 400,
          data: {
            'code': 'VALIDATION_ERROR',
            'message': 'Dữ liệu không hợp lệ',
            'fieldErrors': {'displayName': 'Bắt buộc'},
          },
        );

        final dioError = DioException(
          requestOptions: RequestOptions(path: '/me'),
          type: DioExceptionType.badResponse,
          response: response,
        );

        final exception = ApiException.fromDioException(dioError);
        expect(exception.statusCode, 400);
        expect(exception.code, 'VALIDATION_ERROR');
        expect(exception.message, 'Dữ liệu không hợp lệ');
        expect(exception.fieldErrors?['displayName'], 'Bắt buộc');
      },
    );

    test('badResponse with HTTP 401 returns default Vietnamese error', () {
      final response = Response(
        requestOptions: RequestOptions(path: '/me'),
        statusCode: 401,
      );

      final dioError = DioException(
        requestOptions: RequestOptions(path: '/me'),
        type: DioExceptionType.badResponse,
        response: response,
      );

      final exception = ApiException.fromDioException(dioError);
      expect(exception.statusCode, 401);
      expect(exception.message, contains('Phiên làm việc đã hết hạn'));
    });
  });
}
