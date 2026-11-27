// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'popular_category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PopularCategory _$PopularCategoryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'link'],
    disallowNullValues: const ['name', 'link'],
  );
  return PopularCategory(
    name: json['name'] as String,
    link: json['link'] as String,
    additionalProperties:
        PopularCategory._extras(json, 'additionalProperties') == null
        ? const {}
        : PopularCategory._readExtras(
            PopularCategory._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PopularCategoryToJson(PopularCategory instance) =>
    <String, dynamic>{'name': instance.name, 'link': instance.link};
