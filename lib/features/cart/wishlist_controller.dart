import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../web_pages.dart';
import 'wishlist.dart';

final favoriteIdsProvider =
    AsyncNotifierProvider<FavoriteController, List<int>>(
      FavoriteController.new,
      retry: (count, error) => null,
    );

final wishlistProvider = FutureProvider<List<WishItem>>((ref) async {
  final ids = await ref.watch(favoriteIdsProvider.future);
  if (ids.isEmpty) return const [];
  final dio = ref.read(dioProvider);
  try {
    return await _pages(dio);
  } on DioException catch (error) {
    throw favoriteError(error);
  }
}, retry: (count, error) => null);

class FavoriteController extends AsyncNotifier<List<int>> {
  var _pushing = false;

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
      return await _load();
    } on DioException catch (error) {
      if (state.hasValue) return state.value!;
      throw favoriteError(error);
    }
  }

  Future<void> add(List<int> ids) => _send('POST', ids);

  Future<void> remove(List<int> ids) => _send('DELETE', ids);

  Future<void> toggle(int id) {
    final ids = state.value ?? const <int>[];
    if (ids.contains(id)) return remove([id]);
    return add([id]);
  }

  /// Copies loaded guest ids onto the account, then reloads.
  /// `writeJwt` calls this. Ids still loading are not copied.
  Future<void> pushAll() async {
    if (_pushing) return;
    final ids = state.value;
    _pushing = true;
    try {
      if (ids != null && ids.isNotEmpty) {
        try {
          await _send('POST', ids, store: false);
        } on ApiException {
          // The account list is loaded next.
        }
      }
    } finally {
      _pushing = false;
    }
    if (!ref.mounted) return;
    ref.invalidateSelf();
  }

  Future<void> _reload() async {
    if (!ref.mounted) return;
    ref.invalidateSelf();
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
      final failure = favoriteError(error);
      if (store && state.value == null && ref.mounted) {
        state = AsyncError(failure, StackTrace.current);
      }
      throw failure;
    }
  }
}

/// shortcut: stops after 20 pages, raise the cap if a wishlist can be longer.
Future<List<WishItem>> _pages(Dio dio) async {
  final items = <WishItem>[];
  var page = 1;
  while (page <= 20) {
    final response = await dio.get<Object>(
      '/api/catalog/favorite-products/full',
      queryParameters: {'page': page},
    );
    items.addAll(readWishlist(response.data));
    final pages = wishlistPages(response.data);
    if (pages == null || page >= pages) return items;
    page++;
  }
  return items;
}

ApiException favoriteError(DioException error) {
  final parsed = error.error;
  if (parsed is ApiException) return parsed;
  return ApiException(AppText.requestFailed);
}
