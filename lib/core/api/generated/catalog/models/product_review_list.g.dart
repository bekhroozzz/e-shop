// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_review_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReviewList _$ProductReviewListFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'pagination'],
    disallowNullValues: const ['items', 'pagination'],
  );
  return ProductReviewList(
    items: (json['items'] as List<dynamic>)
        .map((e) => ProductReview.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
    additionalProperties:
        ProductReviewList._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductReviewList._readExtras(
            ProductReviewList._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductReviewListToJson(ProductReviewList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'pagination': instance.pagination.toJson(),
    };
