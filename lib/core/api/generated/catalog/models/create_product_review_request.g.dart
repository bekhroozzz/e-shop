// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_product_review_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateProductReviewRequest _$CreateProductReviewRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'productId',
      'rating',
      'text',
      'size',
      'anonymously',
      'authorName',
      'authorEmail',
    ],
    disallowNullValues: const [
      'productId',
      'rating',
      'text',
      'size',
      'anonymously',
      'authorName',
      'authorEmail',
    ],
  );
  return CreateProductReviewRequest(
    productId: CreateProductReviewRequest._read_productId(json['productId']),
    rating: CreateProductReviewRequest._read_rating(json['rating']),
    text: json['text'] as String,
    size: json['size'] as String,
    anonymously: json['anonymously'] as bool,
    authorName: json['authorName'] as String,
    authorEmail: json['authorEmail'] as String,
    parentReviewId: CreateProductReviewRequest._read_parentReviewId(
      json['parentReviewId'],
    ),
    fit: json['fit'] as String?,
    additionalProperties:
        CreateProductReviewRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : CreateProductReviewRequest._readExtras(
            CreateProductReviewRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CreateProductReviewRequestToJson(
  CreateProductReviewRequest instance,
) => <String, dynamic>{
  'productId': ?CreateProductReviewRequest._write_productId(instance.productId),
  'rating': ?CreateProductReviewRequest._write_rating(instance.rating),
  'text': instance.text,
  'size': instance.size,
  'anonymously': instance.anonymously,
  'authorName': instance.authorName,
  'authorEmail': instance.authorEmail,
  'parentReviewId': ?CreateProductReviewRequest._write_parentReviewId(
    instance.parentReviewId,
  ),
  'fit': ?instance.fit,
};
