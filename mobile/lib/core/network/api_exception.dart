import 'package:dio/dio.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String? code;
  final String message;
  final Map<String, String>? fieldErrors;
  final dynamic originalError;

  const ApiException({
    this.statusCode,
    this.code,
    required this.message,
    this.fieldErrors,
    this.originalError,
  });

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          statusCode: null,
          code: 'TIMEOUT',
          message: 'Kết nối máy chủ quá thời gian. Vui lòng thử lại sau.',
          originalError: e,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          statusCode: null,
          code: 'NETWORK_ERROR',
          message:
              'Không thể kết nối mạng. Vui lòng kiểm tra lại đường truyền.',
          originalError: e,
        );
      case DioExceptionType.badResponse:
        final response = e.response;
        final statusCode = response?.statusCode;
        final data = response?.data;

        if (data is Map<String, dynamic>) {
          final code = data['code'] as String?;
          final message =
              data['message'] as String? ??
              _defaultMessageForStatus(statusCode);
          Map<String, String>? fieldErrors;

          if (data['fieldErrors'] is Map<String, dynamic>) {
            fieldErrors = (data['fieldErrors'] as Map<String, dynamic>).map(
              (key, value) => MapEntry(key, value.toString()),
            );
          }

          return ApiException(
            statusCode: statusCode,
            code: code,
            message: message,
            fieldErrors: fieldErrors,
            originalError: e,
          );
        }

        return ApiException(
          statusCode: statusCode,
          code: 'HTTP_$statusCode',
          message: _defaultMessageForStatus(statusCode),
          originalError: e,
        );
      case DioExceptionType.cancel:
        return ApiException(
          statusCode: null,
          code: 'CANCELLED',
          message: 'Yêu cầu đã bị hủy.',
          originalError: e,
        );
      default:
        return ApiException(
          statusCode: null,
          code: 'UNKNOWN_ERROR',
          message: e.message ?? 'Đã xảy ra lỗi không xác định.',
          originalError: e,
        );
    }
  }

  static String _defaultMessageForStatus(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Dữ liệu không hợp lệ.';
      case 401:
        return 'Phiên làm việc đã hết hạn. Vui lòng đăng nhập lại.';
      case 403:
        return 'Bạn không có quyền thực hiện thao tác này.';
      case 404:
        return 'Không tìm thấy dữ liệu yêu cầu.';
      case 409:
        return 'Xung đột dữ liệu. Vui lòng kiểm tra lại.';
      case 429:
        return 'Hệ thống đang quá tải. Vui lòng thử lại sau.';
      case 500:
      case 502:
      case 503:
        return 'Máy chủ gặp sự cố. Vui lòng thử lại sau.';
      default:
        return 'Đã xảy ra lỗi hệ thống ($statusCode).';
    }
  }

  @override
  String toString() =>
      'ApiException(code: $code, statusCode: $statusCode, message: $message, fieldErrors: $fieldErrors)';
}
