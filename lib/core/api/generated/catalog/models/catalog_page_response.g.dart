// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogPageResponse _$CatalogPageResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['catalogBody'],
    disallowNullValues: const ['breadcrumbs'],
  );
  return CatalogPageResponse(
    banners: json['banners'] as List<dynamic>?,
    catalogBody: CatalogPageResponse._read_catalogBody(json['catalogBody']),
    seo: !json.containsKey('seo')
        ? null
        : CatalogPageResponse._read_seo(json['seo']),
    breadcrumbs: (json['breadcrumbs'] as List<dynamic>?)
        ?.map((e) => Breadcrumb.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        CatalogPageResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogPageResponse._readExtras(
            CatalogPageResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogPageResponseToJson(
  CatalogPageResponse instance,
) => <String, dynamic>{
  'banners': ?instance.banners,
  'catalogBody': CatalogPageResponse._write_catalogBody(instance.catalogBody),
  if (instance.seo case final $value?)
    'seo': CatalogPageResponse._write_seo($value),
  'breadcrumbs': ?instance.breadcrumbs?.map((e) => e.toJson()).toList(),
};
