import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';

void main() {
  test('a 401 refreshes with the cookie and retries the request', () async {
    final session = ApiSession.memory();
    final dio = buildDio(session, baseUrl: 'https://example.test');
    final adapter = _Adapter();
    dio.httpClientAdapter = adapter;

    await dio.post<Object>('/api/auth/check');
    await session.writeJwt('expired');
    final response = await dio.get<Object>('/api/basket');

    expect(response.statusCode, 200);
    expect(adapter.calls, [
      _call('POST', '/api/auth/check'),
      _call(
        'GET',
        '/api/basket',
        authorization: 'Bearer expired',
        cookie: 'refreshToken=aaa',
      ),
      _call('GET', '/api/token/refresh', cookie: 'refreshToken=aaa'),
      _call(
        'GET',
        '/api/basket',
        authorization: 'Bearer fresh',
        cookie: 'refreshToken=bbb',
      ),
    ]);
    expect(await session.readJwt(), 'fresh');
    expect(
      await session.cookieHeader(Uri.parse('https://example.test/api/basket')),
      'refreshToken=bbb',
    );
    expect(
      await session.cookieHeader(Uri.parse('http://example.test/api/basket')),
      isNull,
    );
    expect(await session.readFuser(), 'fuser');
  });

  test('a guest 401 does not try to refresh', () async {
    final session = ApiSession.memory();
    final dio = buildDio(session, baseUrl: 'https://example.test');
    final adapter = _Adapter();
    dio.httpClientAdapter = adapter;
    var logouts = 0;
    session.whenLoggedOut(() async => logouts++);

    await expectLater(
      dio.get<Object>('/api/basket'),
      throwsA(isA<DioException>()),
    );

    expect(adapter.calls.map((call) => call['path']), ['/api/basket']);
    expect(logouts, 0);
  });

  test('the first token and logout notify their own listeners', () async {
    final session = ApiSession.memory();
    var logins = 0;
    var logouts = 0;
    session.whenAuthorized(() async => logins++);
    session.whenLoggedOut(() async => logouts++);

    await session.writeJwt('access');
    await session.writeJwt('refreshed');
    await session.clearSession();

    expect(logins, 1);
    expect(logouts, 1);
  });

  test('logout posts /api/token/clear and drops the local session', () async {
    final session = ApiSession.memory();
    final dio = buildDio(session, baseUrl: 'https://example.test');
    final adapter = _Adapter();
    dio.httpClientAdapter = adapter;

    await dio.post<Object>('/api/auth/check');
    await session.writeJwt('access');
    await endSession(dio, session);

    expect(await session.readJwt(), isNull);
    expect(
      await session.cookieHeader(Uri.parse('https://example.test/api/basket')),
      isNull,
    );
    expect(await session.readFuser(), 'fuser');
    expect(
      adapter.calls.singleWhere((call) => call['path'] == '/api/token/clear'),
      _call('POST', '/api/token/clear', cookie: 'refreshToken=aaa'),
    );
  });
}

Map<String, String?> _call(
  String method,
  String path, {
  String? authorization,
  String? cookie,
}) {
  return {
    'method': method,
    'path': path,
    'authorization': authorization,
    'cookie': cookie,
  };
}

class _Adapter implements HttpClientAdapter {
  final calls = <Map<String, String?>>[];
  var basket = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    if (path == '/api/fuser') {
      return _json({'token': 'fuser', 'success': true}, 200);
    }
    calls.add(
      _call(
        options.method,
        path,
        authorization: options.headers['Authorization'] as String?,
        cookie: options.headers['Cookie'] as String?,
      ),
    );
    if (path == '/api/auth/check') {
      return _json(
        {'token': 'access'},
        200,
        cookies: const [
          'refreshToken=aaa; Max-Age=1200; Path=/; Secure; HttpOnly',
        ],
      );
    }
    if (path == '/api/token/refresh') {
      return _json(
        {'token': 'fresh', 'refreshTokenExpire': 1},
        200,
        cookies: const [
          'refreshToken=bbb; Max-Age=1200; Path=/; Secure; HttpOnly',
        ],
      );
    }
    if (path == '/api/token/clear') {
      return _json(
        '',
        204,
        json: false,
        cookies: const [
          'refreshToken=deleted; Max-Age=0; Path=/; Secure; HttpOnly',
          'PHPSESSID=session; Path=/; HttpOnly',
        ],
      );
    }
    basket++;
    if (basket == 1) return _json({'message': 'expired'}, 401);
    return _json({}, 200);
  }

  ResponseBody _json(
    Object body,
    int status, {
    List<String>? cookies,
    bool json = true,
  }) {
    return ResponseBody.fromString(
      body is String ? body : jsonEncode(body),
      status,
      headers: {
        if (json) Headers.contentTypeHeader: [Headers.jsonContentType],
        'set-cookie': ?cookies,
      },
    );
  }
}
