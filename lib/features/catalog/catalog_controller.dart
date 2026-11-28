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
    this.refreshing = false,
  });

  final CatalogSelection selection;
  final CatalogPageResponse page;
  final bool refreshing;

  List<LinkedProducts> get products => page.catalogBody.products ?? const [];

  String get title {
    final seo = page.seo;
    return seo is SeoData2 ? seo.h1 ?? '' : '';
  }
}

final catalogLoaderProvider =
    Provider<Future<CatalogPageResponse> Function(String path)>((ref) {
      final api = ref.watch(idolApiProvider);
      return (path) async {
        try {
          return await api.catalog.getCatalogPath(path: path);
        } on DioException catch (error) {
          final parsed = error.error;
          if (parsed is ApiException) throw parsed;
          throw ApiException(AppText.requestFailed);
        }
      };
    });

final catalogProvider =
    AsyncNotifierProvider.family<CatalogController, CatalogView, String>(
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
        CatalogView(selection: selection, page: current.page, refreshing: true),
      );
    }
    state = await AsyncValue.guard(() => _load(selection));
  }

  Future<void> openSection(String url) {
    return apply(CatalogSelection(path: catalogSection(url)));
  }

  Future<void> reset() {
    final path = state.value?.selection.path ?? catalogSection(scope);
    return apply(CatalogSelection(path: path, q: state.value?.selection.q));
  }

  Future<CatalogView> _load(CatalogSelection selection) async {
    final page = await ref.read(catalogLoaderProvider)(
      catalogRequestPath(selection),
    );
    return CatalogView(selection: selection, page: page);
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
      final parsed = error.error;
      if (parsed is ApiException) throw parsed;
      throw ApiException(AppText.requestFailed);
    }
  }
}

final searchHistoryProvider = NotifierProvider<SearchHistory, List<String>>(
  SearchHistory.new,
);

class SearchHistory extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void add(String query) {
    final text = query.trim();
    if (text.isEmpty) return;
    state = [
      text,
      for (final item in state)
        if (item.toLowerCase() != text.toLowerCase()) item,
    ].take(8).toList();
  }

  void clear() => state = const [];
}

final popularProvider = FutureProvider<List<LinkedProducts>>((ref) {
  return ref.watch(searchClientProvider).popular();
});

final suggestProvider = FutureProvider.family<SearchSuggest, String>((
  ref,
  query,
) {
  return ref.watch(searchClientProvider).suggest(query);
});
