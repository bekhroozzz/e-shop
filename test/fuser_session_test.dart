import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';

void main() {
  test(
    'keeps the anonymous fuser token after the bearer is set and cleared',
    () async {
      final session = ApiSession.memory();
      final dio = buildDio(session, baseUrl: 'https://example.test');
      final adapter = _Adapter(token: _jwt(exp: 4_000_000_000));
      dio.httpClientAdapter = adapter;

      await dio.get<Object>('/api/basket');
      await session.writeJwt('user-jwt');
      await dio.get<Object>('/api/basket');
      await session.clearJwt();
      await dio.get<Object>('/api/basket');

      expect(adapter.fuserCalls, 1);
      expect(adapter.deviceIds.toSet(), hasLength(1));
      expect(adapter.calls, [
        [adapter.token, null, '216'],
        [adapter.token, 'Bearer user-jwt', '216'],
        [adapter.token, null, '216'],
      ]);
      expect(await session.readFuser(), adapter.token);
    },
  );

  test('replaces an expired fuser token', () async {
    final session = ApiSession.memory();
    await session.writeFuser(_jwt(exp: 1));
    final dio = buildDio(session, baseUrl: 'https://example.test');
    final adapter = _Adapter(token: _jwt(exp: 4_000_000_000));
    dio.httpClientAdapter = adapter;

    await dio.get<Object>('/api/basket');

    expect(adapter.fuserCalls, 1);
    expect(adapter.calls.single.first, adapter.token);
  });
}

String _jwt({required int exp}) {
  String part(Object value) {
    return base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  }

  return '${part({'alg': 'none'})}.${part({'exp': exp})}.x';
}

class _Adapter implements HttpClientAdapter {
  _Adapter({required this.token});

  final String token;
  var fuserCalls = 0;
  final calls = <List<String?>>[];
  final deviceIds = <String>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path == '/api/fuser') {
      fuserCalls++;
      return ResponseBody.fromString(
        jsonEncode({'token': token, 'success': true}),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    deviceIds.add(options.headers['deviceUUID'] as String);
    calls.add([
      options.headers['Fuser-Token'] as String?,
      options.headers['Authorization'] as String?,
      options.headers['User-Location-Id'] as String?,
    ]);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
