// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_review_preset.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReviewPreset _$ProductReviewPresetFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['fitItems'],
    disallowNullValues: const ['fitItems'],
  );
  return ProductReviewPreset(
    productId: ProductReviewPreset._read_productId(json['productId']),
    size: json['size'] as String?,
    fitItems: (json['fitItems'] as List<dynamic>)
        .map((e) => FitItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProductReviewPreset._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductReviewPreset._readExtras(
            ProductReviewPreset._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductReviewPresetToJson(
  ProductReviewPreset instance,
) => <String, dynamic>{
  'productId': ?ProductReviewPreset._write_productId(instance.productId),
  'size': ?instance.size,
  'fitItems': instance.fitItems.map((e) => e.toJson()).toList(),
};
