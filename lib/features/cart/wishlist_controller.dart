import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import 'wishlist.dart';

/// Color product id for a cart line's product code. Cached for the session.
final cartColorIdProvider = NotifierProvider<CartColorIds, Map<String, int>>(
  CartColorIds.new,
);

class CartColorIds extends Notifier<Map<String, int>> {
  final _busy = <String, Future<int?>>{};

  @override
  Map<String, int> build() => const {};

  void ensure(String code) {
    unawaited(resolve(code).catchError((Object _) => null));
  }

  Future<int?> resolve(String code) {
    final cached = state[code];
    if (cached != null) return Future.value(cached);
    return _busy[code] ??= _load(code);
  }

  Future<int?> _load(String code) async {
    try {
      final response = await ref
          .read(dioProvider)
          .get<Object>('/api/catalog/product/${Uri.encodeComponent(code)}/');
      final id = favoriteColorId(response.data);
      if (!ref.mounted) return id;
      if (id != null) state = {...state, code: id};
      return id;
    } on DioException catch (error) {
      throw apiFailure(error);
    } finally {
      _busy.remove(code);
    }
  }
}

final favoriteIdsProvider =
    AsyncNotifierProvider<FavoriteController, List<int>>(
      FavoriteController.new,
      retry: (count, error) => null,
    );

/// Read, not watched: a heart tap must not download every page again. The
/// screen hides unfavorited items. Login, logout, and a refresh reload it.
final wishlistProvider = FutureProvider<List<WishItem>>((ref) async {
  final ids = await ref.read(favoriteIdsProvider.future);
  if (ids.isEmpty) return const [];
  final dio = ref.read(dioProvider);
  final guest = !await _signedIn(ref.read(apiSessionProvider));
  try {
    if (!guest) return await _pages(dio);
    final response = await dio.get<Object>(
      '/api/catalog/by-ids/',
      queryParameters: {
        'ids[]': ListParam(ids, ListFormat.multi),
        'full': true,
        'size': ids.length,
        'page': 1,
      },
    );
    return readWishlist(response.data);
  } on DioException catch (error) {
    throw apiFailure(error);
  }
}, retry: (count, error) => null);

class FavoriteController extends AsyncNotifier<List<int>> {
  var _pushing = false;
  final _busy = <int>{};

  @override
  Future<List<int>> build() async {
    final session = ref.read(apiSessionProvider);
    final login = pushAll;
    final logout = _reload;
    session.whenAuthorized(login);
    session.whenLoggedOut(logout);
    ref.onDispose(() {
      session.dropAuthorized(login);
      session.dropLoggedOut(logout);
    });
    try {
      if (!await _signedIn(session)) return await session.readFavorites();
      return await _load();
    } on DioException catch (error) {
      if (state.hasValue) return state.value!;
      throw apiFailure(error);
    }
  }

  Future<void> add(List<int> ids) => _change('POST', ids);

  Future<void> remove(List<int> ids) => _change('DELETE', ids);

  /// A second tap on the same heart is dropped while the first is in flight.
  Future<void> toggle(int id) async {
    if (!_busy.add(id)) return;
    try {
      final ids = state.value ?? const <int>[];
      await (ids.contains(id) ? remove([id]) : add([id]));
    } finally {
      _busy.remove(id);
    }
  }

  /// Sends the ids saved on the device to the account in one request, then
  /// reloads. `writeJwt` calls this. Ids stay local if the request fails.
  Future<void> pushAll() async {
    if (_pushing) return;
    _pushing = true;
    try {
      final session = ref.read(apiSessionProvider);
      final ids = await session.readFavorites();
      if (ids.isNotEmpty) {
        try {
          await _send('POST', ids, store: false);
          await session.writeFavorites(const []);
        } on ApiException {
          // They go again on the next login.
        }
      }
    } finally {
      _pushing = false;
    }
    if (!ref.mounted) return;
    ref.invalidate(wishlistProvider);
    ref.invalidateSelf();
  }

  Future<void> _reload() async {
    if (!ref.mounted) return;
    ref.invalidate(wishlistProvider);
    ref.invalidateSelf();
  }

  /// A guest keeps ids on the device, the server answers 403.
  Future<void> _change(String method, List<int> ids) async {
    final session = ref.read(apiSessionProvider);
    if (await _signedIn(session)) return _send(method, ids);
    final saved = await session.readFavorites();
    final next = method == 'POST'
        ? [...ids.toSet().where((id) => !saved.contains(id)), ...saved]
        : [
            for (final id in saved)
              if (!ids.contains(id)) id,
          ];
    await session.writeFavorites(next);
    if (ref.mounted) state = AsyncData(next);
  }

  Future<List<int>> _load() async {
    final response = await ref
        .read(dioProvider)
        .get<Object>('/api/catalog/favorite-products');
    return readFavoriteIds(response.data);
  }

  Future<void> _send(String method, List<int> ids, {bool store = true}) async {
    if (ids.isEmpty) return;
    final dio = ref.read(dioProvider);
    try {
      final response = await dio.request<Object>(
        '/api/catalog/favorite-products',
        queryParameters: {'ids[]': ListParam(ids, ListFormat.multi)},
        options: Options(method: method),
      );
      if (!store || !ref.mounted) return;
      final data = response.data;
      final next = data is List ? readFavoriteIds(data) : await _load();
      if (!ref.mounted) return;
      state = AsyncData(next);
    } on DioException catch (error) {
      final failure = apiFailure(error);
      if (store && state.value == null && ref.mounted) {
        state = AsyncError(failure, StackTrace.current);
      }
      throw failure;
    }
  }
}

Future<bool> _signedIn(ApiSession session) async =>
    (await session.readJwt())?.isNotEmpty == true;

/// shortcut: stops after 20 pages, raise the cap if a wishlist can be longer.
Future<List<WishItem>> _pages(Dio dio) async {
  Future<Object?> page(int number) async {
    final response = await dio.get<Object>(
      '/api/catalog/favorite-products/full',
      queryParameters: {'page': number},
    );
    return response.data;
  }

  final first = await page(1);
  final last = (wishlistPages(first) ?? 1).clamp(1, 20);
  final rest = await Future.wait([for (var n = 2; n <= last; n++) page(n)]);
  return [
    for (final data in [first, ...rest]) ...readWishlist(data),
  ];
}
