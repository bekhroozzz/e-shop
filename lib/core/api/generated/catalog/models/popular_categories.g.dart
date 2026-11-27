// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'popular_categories.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PopularCategories _$PopularCategoriesFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'items'],
    disallowNullValues: const ['title', 'items'],
  );
  return PopularCategories(
    title: json['title'] as String,
    items: (json['items'] as List<dynamic>)
        .map((e) => PopularCategory.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        PopularCategories._extras(json, 'additionalProperties') == null
        ? const {}
        : PopularCategories._readExtras(
            PopularCategories._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PopularCategoriesToJson(PopularCategories instance) =>
    <String, dynamic>{
      'title': instance.title,
      'items': instance.items.map((e) => e.toJson()).toList(),
    };
