// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'popular_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PopularResponse _$PopularResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['categories', 'products'],
    disallowNullValues: const ['categories', 'products'],
  );
  return PopularResponse(
    categories: PopularCategories.fromJson(
      json['categories'] as Map<String, dynamic>,
    ),
    products: ProductSearchResult.fromJson(
      json['products'] as Map<String, dynamic>,
    ),
    additionalProperties:
        PopularResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PopularResponse._readExtras(
            PopularResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PopularResponseToJson(PopularResponse instance) =>
    <String, dynamic>{
      'categories': instance.categories.toJson(),
      'products': instance.products.toJson(),
    };
