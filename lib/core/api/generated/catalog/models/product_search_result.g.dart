// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_search_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSearchResult _$ProductSearchResultFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['size', 'from', 'total', 'pagination'],
    disallowNullValues: const ['size', 'from', 'total', 'items', 'pagination'],
  );
  return ProductSearchResult(
    size: ProductSearchResult._read_size(json['size']),
    from: ProductSearchResult._read_from(json['from']),
    total: ProductSearchResult._read_total(json['total']),
    items: (json['items'] as List<dynamic>?)
        ?.map((e) => Map<String, String>.from(e as Map))
        .toList(),
    pagination: ProductSearchResult._read_pagination(json['pagination']),
    additionalProperties:
        ProductSearchResult._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductSearchResult._readExtras(
            ProductSearchResult._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductSearchResultToJson(
  ProductSearchResult instance,
) => <String, dynamic>{
  'size': ?ProductSearchResult._write_size(instance.size),
  'from': ?ProductSearchResult._write_from(instance.from),
  'total': ?ProductSearchResult._write_total(instance.total),
  'items': ?instance.items,
  'pagination': ?ProductSearchResult._write_pagination(instance.pagination),
};
