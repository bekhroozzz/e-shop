import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/features/cart/wishlist_controller.dart';

void main() {
  test(
    'a guest keeps favorites on the device and sends them at login',
    () async {
      final api = _Api();
      final (container, session) = await _setup(api);
      final notifier = container.read(favoriteIdsProvider.notifier);
      expect(await container.read(favoriteIdsProvider.future), isEmpty);

      await notifier.add([1, 2]);
      await notifier.add([2, 3]);
      expect(await session.readFavorites(), [3, 1, 2]);
      expect(container.read(favoriteIdsProvider).value, [3, 1, 2]);

      await notifier.remove([1]);
      expect(await session.readFavorites(), [3, 2]);
      expect(api.requests, isEmpty);

      await session.writeJwt('token');

      final posts = api.requests.where((r) => r.startsWith('POST')).toList();
      expect(posts, ['POST /api/catalog/favorite-products ids[]=3,2']);
      expect(await session.readFavorites(), isEmpty);
      expect(await container.read(favoriteIdsProvider.future), [3, 2]);
    },
  );

  test('local ids stay when the login push fails', () async {
    final api = _Api(failPost: true);
    final (container, session) = await _setup(api);
    await container.read(favoriteIdsProvider.future);
    await container.read(favoriteIdsProvider.notifier).add([5]);

    await session.writeJwt('token');

    expect(await session.readFavorites(), [5]);
  });

  test('a second tap on a heart waits for the first request', () async {
    final gate = Completer<void>();
    final api = _Api(hold: gate);
    final (container, session) = await _setup(api);
    await session.writeJwt('token');
    await container.read(favoriteIdsProvider.future);
    final notifier = container.read(favoriteIdsProvider.notifier);

    final first = notifier.toggle(7);
    await Future<void>.delayed(Duration.zero);
    await notifier.toggle(7);
    gate.complete();
    await first;

    expect(api.requests.where((r) => r.startsWith('POST')), hasLength(1));
  });
}

Future<(ProviderContainer, ApiSession)> _setup(_Api api) async {
  final session = ApiSession.memory();
  await session.writeFuser('guest');
  final dio = buildDio(session, baseUrl: 'https://example.test');
  dio.httpClientAdapter = api;
  final container = ProviderContainer(
    overrides: [
      apiSessionProvider.overrideWithValue(session),
      dioProvider.overrideWithValue(dio),
    ],
  );
  addTearDown(container.dispose);
  return (container, session);
}

class _Api implements HttpClientAdapter {
  _Api({this.failPost = false, this.hold});

  final bool failPost;
  final Completer<void>? hold;
  final requests = <String>[];
  final _saved = <int>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    if (uri.path != '/api/catalog/favorite-products') {
      return _json({'message': 'no'}, 500);
    }
    final ids = (uri.queryParametersAll['ids[]'] ?? []).map(int.parse).toList();
    requests.add(
      '${options.method} ${uri.path}'
      '${ids.isEmpty ? '' : ' ids[]=${ids.join(',')}'}',
    );
    if (options.method == 'POST') {
      await hold?.future;
      if (failPost) return _json({'message': 'fail'}, 500);
      _saved.addAll(ids);
    }
    return _json([
      for (final id in _saved) {'productId': id, 'date': '2026-12-06'},
    ]);
  }

  ResponseBody _json(Object body, [int status = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
