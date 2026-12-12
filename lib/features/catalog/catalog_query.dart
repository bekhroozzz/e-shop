import '../../core/api/generated/catalog/models/abstract_filter_view.dart';
import '../../core/api/generated/catalog/models/catalog_body_page.dart';
import '../../core/api/generated/catalog/models/catalog_body_page_sort_item_value.dart';
import '../../core/api/generated/catalog/models/catalog_page_response.dart';
import '../../core/api/generated/catalog/models/filter_tag_item.dart';
import '../../core/api/generated/catalog/models/linked_products.dart';
import '../../core/api/generated/catalog/models/product2.dart';
import '../../core/format.dart';

/// Women's dresses. Verified on staging: tags, filters, and products.
const womenDressesPath = '/catalog/woman/odezhda/platya/';

class CatalogSelection {
  const CatalogSelection({
    required this.path,
    this.sort = 'default',
    this.order = 'desc',
    this.filters = const {},
    this.priceFrom,
    this.priceTo,
    this.q,
  });

  /// Section path without a query, starting with `/catalog`.
  final String path;
  final String sort;
  final String order;
  final Map<String, List<String>> filters;
  final int? priceFrom;
  final int? priceTo;
  final String? q;

  bool get isNarrowed =>
      sort != 'default' ||
      order != 'desc' ||
      filters.isNotEmpty ||
      priceFrom != null ||
      priceTo != null ||
      (q != null && q!.isNotEmpty);

  CatalogSelection toggle(String code, String value) {
    final next = {
      for (final entry in filters.entries) entry.key: [...entry.value],
    };
    final values = next[code] ?? <String>[];
    if (values.contains(value)) {
      values.remove(value);
    } else {
      values.add(value);
    }
    if (values.isEmpty) {
      next.remove(code);
    } else {
      next[code] = values;
    }
    return CatalogSelection(
      path: path,
      sort: sort,
      order: order,
      filters: next,
      priceFrom: priceFrom,
      priceTo: priceTo,
      q: q,
    );
  }
}

/// Path argument of `GET /api/catalog/?path=`.
/// Brackets stay literal: Dio encodes the whole argument once.
String catalogRequestPath(CatalogSelection selection, {int page = 1}) {
  final params = <String>[
    'sort=${selection.sort}',
    'order=${selection.order}',
    for (final entry in selection.filters.entries)
      for (final value in entry.value)
        '${entry.key}[]=${Uri.encodeQueryComponent(value)}',
    if (selection.priceFrom != null) 'price[from]=${selection.priceFrom}',
    if (selection.priceTo != null) 'price[to]=${selection.priceTo}',
    if (selection.q != null && selection.q!.isNotEmpty)
      'q=${Uri.encodeQueryComponent(selection.q!)}',
    if (page > 1) 'page=$page',
  ];
  final bare =
      page == 1 &&
      selection.sort == 'default' &&
      selection.order == 'desc' &&
      selection.filters.isEmpty &&
      selection.priceFrom == null &&
      selection.priceTo == null &&
      (selection.q == null || selection.q!.isEmpty);
  if (bare) return selection.path;
  final base = selection.path.endsWith('/')
      ? selection.path
      : '${selection.path}/';
  return '$base?${params.join('&')}';
}

String catalogSection(String url) {
  final withRoot = url.startsWith('/catalog') ? url : '/catalog$url';
  final query = withRoot.indexOf('?');
  final path = query == -1 ? withRoot : withRoot.substring(0, query);
  return path.endsWith('/') ? path : '$path/';
}

class SortOption {
  const SortOption({
    required this.name,
    required this.sort,
    required this.order,
    required this.selected,
  });

  final String name;
  final String sort;
  final String order;
  final bool selected;
}

class FacetItem {
  const FacetItem({
    required this.title,
    required this.value,
    required this.checked,
    this.hex,
  });

  final String title;
  final String value;
  final bool checked;
  final String? hex;
}

class Facet {
  const Facet({
    required this.code,
    required this.type,
    required this.name,
    required this.items,
    this.min,
    this.max,
    this.from,
    this.to,
  });

  final String code;
  final String type;
  final String name;
  final List<FacetItem> items;
  final int? min;
  final int? max;
  final int? from;
  final int? to;
}

class CatalogTag {
  const CatalogTag({
    required this.title,
    required this.url,
    required this.selected,
  });

  final String title;
  final String url;
  final bool selected;
}

List<SortOption> readSort(CatalogBodyPage body) {
  final sort = body.sort;
  if (sort == null) return const [];
  return [
    for (final item in sort)
      SortOption(
        name: _text(item['name']),
        sort: _text(item['sort']),
        order: _text(item['order']),
        selected: _flag(item['selected']),
      ),
  ];
}

List<Facet> readFacets(CatalogBodyPage body) {
  final filters = body.filter;
  if (filters == null) return const [];
  return [
    for (final filter in filters)
      if (filter.type != 'hidden' && !_skippedPriceList(filter)) _facet(filter),
  ];
}

List<CatalogTag> readTags(CatalogBodyPage body) {
  final tags = body.tags;
  if (tags == null) return const [];
  return [for (final tag in tags) _tag(tag)];
}

bool catalogTagsFilterInPlace(List<CatalogTag> tags) =>
    tags.any((tag) => tag.title.trim().toLowerCase() == 'все');

int? catalogTotal(CatalogPageResponse page) =>
    page.catalogBody.pagination?['total'];

/// First product-only photo, same order as a compact catalog card.
String? flatCardImage(Product2 product) =>
    catalogCardMedia(product, compact: true).urls.firstOrNull;

String? productImage(Product2 product, {bool smallFirst = false}) {
  final images = product.images;
  final set = smallFirst
      ? images.small ?? images.medium ?? images.large
      : images.medium ?? images.small ?? images.large;
  final src = set == null || set.isEmpty ? null : set.first.src;
  if (src != null && src.isNotEmpty) return src;
  return _urls(product.additionalProperties['cardImages']).firstOrNull;
}

class CatalogCardMedia {
  const CatalogCardMedia({
    required this.urls,
    this.video,
    this.horizontal = false,
  });

  /// Mobile slider order of the website catalog card.
  final List<String> urls;
  final String? video;

  /// Built from `hor_image` / `hor_video` (see `wide`).
  final bool horizontal;
}

/// Mirrors the mobile media rules of idol-frontend `Product/Card/index.vue`
/// (swipe on). Detailed card: etchings on hover, vert image, video.
/// Compact card: etchings first, no vert image, no video.
/// Wide (`one_wide`): horizontal image/video when the template has them.
CatalogCardMedia catalogCardMedia(
  Product2 product, {
  bool compact = false,
  bool wide = false,
}) {
  return _catalogMedia(
    extra: product.additionalProperties,
    images: product.images.toJson(),
    etchingsImages: product.etchingsImages?.toJson(),
    video: product.video,
    videoFirst: product.videoFirst,
    compact: compact,
    wide: wide,
  );
}

/// Same slider as [catalogCardMedia] for a wishlist card [Product2] cannot read.
CatalogCardMedia catalogCardMediaFromMap(Map product) {
  final map = _productMap(product);
  final video = map['video'];
  return _catalogMedia(
    extra: map,
    images: map['images'],
    etchingsImages: map['etchingsImages'],
    video: video is String ? video : null,
    videoFirst: map['videoFirst'] == true,
    compact: false,
    wide: false,
  );
}

CatalogCardMedia _catalogMedia({
  required Map<String, Object?> extra,
  required Object? images,
  required Object? etchingsImages,
  required String? video,
  required bool videoFirst,
  required bool compact,
  required bool wide,
}) {
  final template = extra['cardTemplate'];
  final layout = template is Map ? template : const {};
  final etchings = _urls(extra['etchings']);
  final etchingSet = _urls(extra['cardEtchings'] ?? etchingsImages);
  final hidden = {...etchings, ...etchingSet};
  final photos = [
    for (final url in _urls(extra['cardImages'] ?? images))
      if (!hidden.contains(url)) url,
  ];
  final etchingUrls = etchings.isNotEmpty ? etchings : etchingSet;
  final photo = photos.firstOrNull;
  final etching = etchingUrls.firstOrNull;
  final both = photo != null && etching != null;
  final ordered = compact
      ? (both ? [etching, photo] : (etching != null ? etchingUrls : photos))
      : (both ? [photo, etching] : (photo != null ? photos : etchingUrls));
  final vert = compact ? const <String>[] : _urls(layout['vert_image']);
  final visible =
      (vert.isEmpty
              ? ordered
              : etching != null
              ? [vert.first, etching]
              : [...vert, ...ordered])
          .take(2)
          .toList();
  final horUrls = wide ? _urls(layout['hor_image']) : const <String>[];
  final horVideo = wide && layout['hor_video'] is String
      ? layout['hor_video'] as String
      : '';
  final templateVideo = layout['vert_video'];
  final clip = horVideo.isNotEmpty
      ? horVideo
      : templateVideo is String && templateVideo.isNotEmpty
      ? templateVideo
      : video;
  return CatalogCardMedia(
    urls: horUrls.isNotEmpty
        ? horUrls
        : [...visible, ...photos.where((url) => !visible.contains(url))],
    video: !compact && videoFirst && clip != null && clip.isNotEmpty
        ? clip
        : null,
    horizontal: horUrls.isNotEmpty || horVideo.isNotEmpty,
  );
}

List<String> _urls(Object? value) {
  if (value is String) return value.isEmpty ? const [] : [value];
  if (value is List) return [for (final item in value) ?_url(item)];
  if (value is Map) {
    for (final key in const ['medium', 'small', 'large', 'desktop']) {
      final list = value[key];
      if (list is List && list.isNotEmpty) return _urls(list);
    }
  }
  return const [];
}

String? _url(Object? item) {
  if (item is String) return item.isEmpty ? null : item;
  if (item is! Map) return null;
  for (final key in const ['src', 'webp', 'srcX2']) {
    final url = item[key];
    if (url is String && url.isNotEmpty) return url;
  }
  return null;
}

/// Live cards put `[]` in `templateLayout.vert_image`. The generated union
/// then matches nothing and the whole page fails.
Map<String, Object?> catalogJson(Map data) {
  final json = data.map((key, value) => MapEntry('$key', value));
  final body = json['catalogBody'];
  if (body is! Map) return json;
  final mapped = body.map((key, value) => MapEntry('$key', value));
  final products = mapped['products'];
  if (products is List) {
    mapped['products'] = [
      for (final card in products)
        if (card is Map) ?_validLinked(card),
    ];
  }
  json['catalogBody'] = mapped;
  return json;
}

/// Suggest `elements` are `LinkedProducts`, not the spec's `Product`.
List<LinkedProducts> readLinkedList(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map) ?_tryLinked(_linkedMap(item)),
  ];
}

LinkedProducts? _tryLinked(Map<String, Object?> json) {
  try {
    return LinkedProducts.fromJson(json);
  } catch (_) {
    return null;
  }
}

/// One malformed card must not fail the whole list.
Map<String, Object?>? _validLinked(Map card) {
  final json = _linkedMap(card);
  return _tryLinked(json) == null ? null : json;
}

Map<String, Object?> _linkedMap(Map item) {
  final map = item.map((key, value) => MapEntry('$key', value));
  final products = map['linkedProducts'];
  if (products is List) {
    map['linkedProducts'] = [
      for (final product in products)
        if (product is Map) _productMap(product),
    ];
  }
  return map;
}

/// Cards send shapes the generated `Product2` union cannot read.
Map<String, Object?> _productMap(Map product) {
  final map = product.map((key, value) => MapEntry('$key', value));
  if (map['dimensionGrid'] is List) map['dimensionGrid'] = null;
  final template = map.remove('templateLayout');
  if (template != null) map['cardTemplate'] = template;
  if (map['etchingsImages'] is List) {
    map['cardEtchings'] = map['etchingsImages'];
    map['etchingsImages'] = <String, Object?>{};
  }
  if (map['images'] is List) {
    map['cardImages'] = map['images'];
    map['images'] = <String, Object?>{};
  }
  final video = map['video'];
  if (video is Map) {
    map['video'] = [
      for (final key in const ['max', 'src', 'url']) video[key],
    ].whereType<String>().where((url) => url.isNotEmpty).firstOrNull;
  }
  return map;
}

bool _skippedPriceList(AbstractFilterView filter) =>
    filter.type == 'list' && filter.code == 'price';

Facet _facet(AbstractFilterView filter) {
  final extra = filter.additionalProperties;
  return Facet(
    code: filter.code,
    type: filter.type,
    name: filter.name ?? '',
    items: _items(extra['items']),
    min: readInt(extra['min']),
    max: readInt(extra['max']),
    from: readInt(extra['from']),
    to: readInt(extra['to']),
  );
}

List<FacetItem> _items(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && item['value'] != null && item['title'] != null)
        FacetItem(
          title: '${item['title']}',
          value: '${item['value']}',
          checked: item['checked'] == true,
          hex: item['hexCode'] is String ? item['hexCode'] as String : null,
        ),
  ];
}

CatalogTag _tag(FilterTagItem tag) {
  final selected = tag.additionalProperties['selected'] == true;
  return CatalogTag(title: tag.title, url: tag.url, selected: selected);
}

String _text(CatalogBodyPageSortItemValue? value) {
  return value is CatalogBodyPageSortItemValueString ? value.value : '';
}

bool _flag(CatalogBodyPageSortItemValue? value) {
  return value is CatalogBodyPageSortItemValueBoolean && value.value;
}
