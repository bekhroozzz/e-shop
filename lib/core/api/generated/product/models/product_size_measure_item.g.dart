// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_size_measure_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSizeMeasureItem _$ProductSizeMeasureItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'value', 'sketchNumber'],
    disallowNullValues: const ['name', 'value', 'sketchNumber'],
  );
  return ProductSizeMeasureItem(
    name: json['name'] as String,
    value: json['value'] as String,
    sketchNumber: ProductSizeMeasureItem._read_sketchNumber(
      json['sketchNumber'],
    ),
    additionalProperties:
        ProductSizeMeasureItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductSizeMeasureItem._readExtras(
            ProductSizeMeasureItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductSizeMeasureItemToJson(
  ProductSizeMeasureItem instance,
) => <String, dynamic>{
  'name': instance.name,
  'value': instance.value,
  'sketchNumber': ?ProductSizeMeasureItem._write_sketchNumber(
    instance.sketchNumber,
  ),
};
