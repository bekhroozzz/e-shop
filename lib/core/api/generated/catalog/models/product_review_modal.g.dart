// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_review_modal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReviewModal _$ProductReviewModalFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'productId',
      'article',
      'image',
      'name',
      'size',
      'color',
    ],
    disallowNullValues: const [
      'productId',
      'article',
      'image',
      'name',
      'size',
      'color',
    ],
  );
  return ProductReviewModal(
    productId: ProductReviewModal._read_productId(json['productId']),
    article: json['article'] as String,
    image: json['image'] as String,
    name: json['name'] as String,
    size: json['size'] as String,
    color: json['color'] as String,
    additionalProperties:
        ProductReviewModal._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductReviewModal._readExtras(
            ProductReviewModal._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductReviewModalToJson(ProductReviewModal instance) =>
    <String, dynamic>{
      'productId': ?ProductReviewModal._write_productId(instance.productId),
      'article': instance.article,
      'image': instance.image,
      'name': instance.name,
      'size': instance.size,
      'color': instance.color,
    };
