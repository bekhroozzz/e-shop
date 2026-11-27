// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_size_measure.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSizeMeasure _$ProductSizeMeasureFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['sizeName'],
    disallowNullValues: const ['sizeName', 'measures'],
  );
  return ProductSizeMeasure(
    sizeName: json['sizeName'] as String,
    measures: (json['measures'] as List<dynamic>?)
        ?.map((e) => ProductSizeMeasureItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProductSizeMeasure._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductSizeMeasure._readExtras(
            ProductSizeMeasure._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductSizeMeasureToJson(ProductSizeMeasure instance) =>
    <String, dynamic>{
      'sizeName': instance.sizeName,
      'measures': ?instance.measures?.map((e) => e.toJson()).toList(),
    };
