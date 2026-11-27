// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_product_review_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateProductReviewRequest _$UpdateProductReviewRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['replyNew'],
    disallowNullValues: const ['replyNew'],
  );
  return UpdateProductReviewRequest(
    replyNew: json['replyNew'] as bool,
    additionalProperties:
        UpdateProductReviewRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : UpdateProductReviewRequest._readExtras(
            UpdateProductReviewRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UpdateProductReviewRequestToJson(
  UpdateProductReviewRequest instance,
) => <String, dynamic>{'replyNew': instance.replyNew};
