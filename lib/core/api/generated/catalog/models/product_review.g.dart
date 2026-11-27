// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReview _$ProductReviewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'productId', 'userId', 'rating', 'date'],
    disallowNullValues: const [
      'id',
      'productId',
      'userId',
      'rating',
      'date',
      'fit',
      'fitXmlId',
    ],
  );
  return ProductReview(
    id: ProductReview._read_id(json['id']),
    productId: ProductReview._read_productId(json['productId']),
    userId: ProductReview._read_userId(json['userId']),
    rating: ProductReview._read_rating(json['rating']),
    date: json['date'] as String,
    text: json['text'] as String?,
    size: json['size'] as String?,
    authorName: json['authorName'] as String?,
    storeComment: json['storeComment'] as String?,
    color: !json.containsKey('color')
        ? null
        : ProductReview._read_color(json['color']),
    fit: json['fit'] as String?,
    fitXmlId: json['fitXmlId'] as String?,
    child: (json['child'] as List<dynamic>?)
        ?.map((e) => ProductReview.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProductReview._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductReview._readExtras(
            ProductReview._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductReviewToJson(ProductReview instance) =>
    <String, dynamic>{
      'id': ?ProductReview._write_id(instance.id),
      'productId': ?ProductReview._write_productId(instance.productId),
      'userId': ?ProductReview._write_userId(instance.userId),
      'rating': ?ProductReview._write_rating(instance.rating),
      'date': instance.date,
      'text': ?instance.text,
      'size': ?instance.size,
      'authorName': ?instance.authorName,
      'storeComment': ?instance.storeComment,
      if (instance.color case final $value?)
        'color': ProductReview._write_color($value),
      'fit': ?instance.fit,
      'fitXmlId': ?instance.fitXmlId,
      'child': ?instance.child?.map((e) => e.toJson()).toList(),
    };
