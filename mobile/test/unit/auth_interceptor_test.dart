import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/core/network/auth_interceptor.dart';

void main() {
  group('AuthInterceptor', () {
    test('adds the current bearer token to requests', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(tokenSupplier: () async => 'session-token'),
      );

      await dio.get<void>('/health');

      expect(
        adapter.requestOptions?.headers['Authorization'],
        'Bearer session-token',
      );
    });

    test('rejects request when token retrieval fails', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          tokenSupplier: () async => throw StateError('token unavailable'),
        ),
      );

      await expectLater(
        dio.get<void>('/private'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requestOptions, isNull);
    });
  });
}

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? requestOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestOptions = options;
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
