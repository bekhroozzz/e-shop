// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogRequest _$CatalogRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['sort', 'order', 'page']);
  return CatalogRequest(
    filter: CatalogRequest._read_filter(json['filter']),
    sort: json['sort'] as String?,
    order: json['order'] as String?,
    page: CatalogRequest._read_page(json['page']),
    q: json['q'] as String?,
    additionalProperties:
        CatalogRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogRequest._readExtras(
            CatalogRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogRequestToJson(CatalogRequest instance) =>
    <String, dynamic>{
      'filter': ?CatalogRequest._write_filter(instance.filter),
      'sort': ?instance.sort,
      'order': ?instance.order,
      'page': ?CatalogRequest._write_page(instance.page),
      'q': ?instance.q,
    };
