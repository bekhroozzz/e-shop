// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_page_response_catalog_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogBodyPage _$CatalogBodyPageFromJson(Map<String, dynamic> json) =>
    CatalogBodyPage(
      menu: (json['menu'] as List<dynamic>?)
          ?.map((e) => PageMenuItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      templates: (json['templates'] as List<dynamic>?)
          ?.map((e) => CatalogTemplateItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      sort: CatalogBodyPage._read_sort(json['sort']),
      filter: (json['filter'] as List<dynamic>?)
          ?.map((e) => AbstractFilterView.fromJson(e as Map<String, dynamic>))
          .toList(),
      tags: (json['tags'] as List<dynamic>?)
          ?.map((e) => FilterTagItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: CatalogBodyPage._read_pagination(json['pagination']),
      products: (json['products'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      additionalProperties:
          CatalogBodyPage._extras(json, 'additionalProperties') == null
          ? const {}
          : CatalogBodyPage._readExtras(
              CatalogBodyPage._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$CatalogBodyPageToJson(CatalogBodyPage instance) =>
    <String, dynamic>{
      'menu': ?instance.menu?.map((e) => e.toJson()).toList(),
      'templates': ?instance.templates?.map((e) => e.toJson()).toList(),
      'sort': ?CatalogBodyPage._write_sort(instance.sort),
      'filter': ?instance.filter?.map((e) => e.toJson()).toList(),
      'tags': ?instance.tags?.map((e) => e.toJson()).toList(),
      'pagination': ?CatalogBodyPage._write_pagination(instance.pagination),
      'products': ?instance.products,
    };

CatalogBodyPage2 _$CatalogBodyPage2FromJson(Map<String, dynamic> json) =>
    CatalogBodyPage2(
      sort: CatalogBodyPage2._read_sort(json['sort']),
      filter: (json['filter'] as List<dynamic>?)
          ?.map((e) => AbstractFilterView.fromJson(e as Map<String, dynamic>))
          .toList(),
      tags: (json['tags'] as List<dynamic>?)
          ?.map((e) => FilterTagItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: CatalogBodyPage2._read_pagination(json['pagination']),
      products: (json['products'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      additionalProperties:
          CatalogBodyPage2._extras(json, 'additionalProperties') == null
          ? const {}
          : CatalogBodyPage2._readExtras(
              CatalogBodyPage2._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$CatalogBodyPage2ToJson(CatalogBodyPage2 instance) =>
    <String, dynamic>{
      'sort': ?CatalogBodyPage2._write_sort(instance.sort),
      'filter': ?instance.filter?.map((e) => e.toJson()).toList(),
      'tags': ?instance.tags?.map((e) => e.toJson()).toList(),
      'pagination': ?CatalogBodyPage2._write_pagination(instance.pagination),
      'products': ?instance.products,
    };
