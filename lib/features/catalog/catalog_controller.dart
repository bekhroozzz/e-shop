import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/api/generated/catalog/models/catalog_page_response.dart';
import '../../core/api/generated/catalog/models/catalog_page_response2_seo.dart';
import '../../core/api/generated/catalog/models/linked_products.dart';
import '../../web_pages.dart';
import 'catalog_query.dart';

class CatalogView {
  const CatalogView({
    required this.selection,
    required this.page,
    required this.sectionTitle,
    this.refreshing = false,
    this.more = const [],
    this.loadedPage = 1,
    this.loadingMore = false,
  });

  final CatalogSelection selection;

  /// First page. Later pages are in [more].
  final CatalogPageResponse page;
  final List<LinkedProducts> more;
  final int loadedPage;
  final bool loadingMore;

  /// Title of the section the user opened. Tag filters do not replace it.
  /// Nullable so a hot reload of an older instance does not crash the list.
  final String? sectionTitle;
  final bool refreshing;

  List<LinkedProducts> get products => [
    ...page.catalogBody.products ?? const <LinkedProducts>[],
    ...more,
  ];

  int get pages => page.catalogBody.pagination?['pages'] ?? 1;

  CatalogView _with({
    List<LinkedProducts> add = const [],
    int? loaded,
    bool loadingMore = false,
  }) {
    return CatalogView(
      selection: selection,
      page: page,
      sectionTitle: sectionTitle,
      more: [...more, ...add],
      loadedPage: loaded ?? loadedPage,
      loadingMore: loadingMore,
    );
  }

  String get title {
    final kept = sectionTitle;
    if (kept != null && kept.isNotEmpty) return kept;
    final seo = page.seo;
    return seo is SeoData2 ? seo.h1 ?? '' : '';
  }
}

final catalogLoaderProvider =
    Provider<Future<CatalogPageResponse> Function(String path)>((ref) {
      final dio = ref.watch(dioProvider);
      return (path) async {
        try {
          final response = await dio.get<Object>(
            '/api/catalog/',
            queryParameters: {'path': path},
          );
          final data = response.data;
          if (data is! Map) throw ApiException(AppText.requestFailed);
          return CatalogPageResponse.fromJson(catalogJson(data));
        } on DioException catch (error) {
          throw apiFailure(error);
        }
      };
    });

final catalogProvider =
    AsyncNotifierProvider.autoDispose
        .family<CatalogController, CatalogView, String>(
      CatalogController.new,
      retry: (count, error) => null,
    );

class CatalogController extends AsyncNotifier<CatalogView> {
  CatalogController(this.scope);

  final String scope;

  @override
  Future<CatalogView> build() {
    return _load(_initial(scope));
  }

  Future<void> apply(CatalogSelection selection) async {
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        CatalogView(
          selection: selection,
          page: current.page,
          sectionTitle: current.sectionTitle,
          more: current.more,
          loadedPage: current.loadedPage,
          refreshing: true,
        ),
      );
    }
    final kept = current?.sectionTitle;
    final next = await AsyncValue.guard(
      () => _load(selection, sectionTitle: kept),
    );
    if (ref.mounted) state = next;
  }

  Future<void> openSection(String url) {
    return apply(CatalogSelection(path: catalogSection(url)));
  }

  Future<void> reset() {
    final path = state.value?.selection.path ?? catalogSection(scope);
    return apply(CatalogSelection(path: path, q: state.value?.selection.q));
  }

  /// Pull-to-refresh. Filters stay. A failed load keeps the list.
  Future<void> reload() async {
    final current = state.value;
    final next = await _load(
      current?.selection ?? _initial(scope),
      sectionTitle: current?.sectionTitle,
    );
    if (ref.mounted) state = AsyncData(next);
  }

  Future<void> loadMore() async {
    final view = state.value;
    if (view == null ||
        view.loadingMore ||
        view.refreshing ||
        view.loadedPage >= view.pages) {
      return;
    }
    state = AsyncData(view._with(loadingMore: true));
    final next = view.loadedPage + 1;
    final result = await AsyncValue.guard(
      () => ref.read(catalogLoaderProvider)(
        catalogRequestPath(view.selection, page: next),
      ),
    );
    if (!ref.mounted) return;
    // apply/reload replaced the view meanwhile.
    final latest = state.value;
    if (latest == null ||
        !latest.loadingMore ||
        !identical(latest.page, view.page)) {
      return;
    }
    final loaded = result.value;
    state = AsyncData(
      loaded == null
          ? latest._with()
          : latest._with(
              add: loaded.catalogBody.products ?? const [],
              loaded: next,
            ),
    );
  }

  Future<CatalogView> _load(
    CatalogSelection selection, {
    String? sectionTitle,
  }) async {
    final page = await ref.read(catalogLoaderProvider)(
      catalogRequestPath(selection),
    );
    final seo = page.seo;
    final h1 = seo is SeoData2 ? seo.h1 ?? '' : '';
    return CatalogView(
      selection: selection,
      page: page,
      sectionTitle: sectionTitle != null && sectionTitle.isNotEmpty
          ? sectionTitle
          : h1,
    );
  }
}

CatalogSelection _initial(String scope) {
  if (scope.startsWith('q:')) {
    return CatalogSelection(path: '/catalog/', q: scope.substring(2));
  }
  return CatalogSelection(path: catalogSection(scope));
}

class SearchHit {
  const SearchHit({required this.name, required this.url});

  final String name;
  final String url;
}

class SearchSuggest {
  const SearchSuggest({required this.sections, required this.products});

  final List<SearchHit> sections;
  final List<LinkedProducts> products;

  bool get isEmpty => sections.isEmpty && products.isEmpty;
}

final searchClientProvider = Provider<SearchClient>((ref) {
  return SearchClient(ref.watch(dioProvider));
});

class SearchClient {
  SearchClient(this._dio);

  final Dio _dio;

  Future<List<LinkedProducts>> popular() async {
    final data = await _get('/api/catalog/popular/');
    final products = data['products'];
    if (products is! Map) return const [];
    return readLinkedList(products['items']);
  }

  Future<SearchSuggest> suggest(String query) async {
    final data = await _get('/api/search/', query: {'q': query});
    return SearchSuggest(
      sections: [
        for (final item
            in data['sections'] is List ? data['sections'] as List : const [])
          if (item is Map &&
              item['name'] is String &&
              item['sectionPageUrl'] is String)
            SearchHit(
              name: item['name'] as String,
              url: item['sectionPageUrl'] as String,
            ),
      ],
      products: readLinkedList(data['elements']),
    );
  }

  Future<Map<String, Object?>> _get(
    String path, {
    Map<String, Object?>? query,
  }) async {
    try {
      final response = await _dio.get<Object>(path, queryParameters: query);
      final data = response.data;
      if (data is Map) {
        return data.map((key, value) => MapEntry('$key', value));
      }
      throw ApiException(AppText.requestFailed);
    } on DioException catch (error) {
      throw apiFailure(error);
    }
  }
}

final searchHistoryProvider =
    AsyncNotifierProvider<SearchHistory, List<String>>(SearchHistory.new);

/// The original keeps "ВЫ ИСКАЛИ" after the process is killed.
class SearchHistory extends AsyncNotifier<List<String>> {
  static const _key = 'search_history';
  final _storage = secureStorage;

  @override
  Future<List<String>> build() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is String && item.trim().isNotEmpty) item,
      ];
    } on FormatException {
      return const [];
    }
  }

  Future<void> add(String query) async {
    final next = rememberQuery(state.value ?? const [], query);
    state = AsyncData(next);
    await _storage.write(key: _key, value: jsonEncode(next));
  }

  Future<void> clear() async {
    state = const AsyncData([]);
    await _storage.delete(key: _key);
  }
}

List<String> rememberQuery(List<String> history, String query) {
  final text = query.trim();
  if (text.isEmpty) return history;
  return [
    text,
    for (final item in history)
      if (item.toLowerCase() != text.toLowerCase()) item,
  ].take(8).toList();
}

final popularProvider = FutureProvider<List<LinkedProducts>>((ref) {
  return ref.watch(searchClientProvider).popular();
});

final suggestProvider = FutureProvider.autoDispose
    .family<SearchSuggest, String>((ref, query) {
      return ref.watch(searchClientProvider).suggest(query);
    });
