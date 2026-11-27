// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personal_reviews_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonalReviewsResponse _$PersonalReviewsResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['offers', 'fitItems'],
    disallowNullValues: const ['offers', 'fitItems'],
  );
  return PersonalReviewsResponse(
    offers: (json['offers'] as List<dynamic>)
        .map((e) => OfferResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    fitItems: (json['fitItems'] as List<dynamic>)
        .map((e) => FitItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        PersonalReviewsResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PersonalReviewsResponse._readExtras(
            PersonalReviewsResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PersonalReviewsResponseToJson(
  PersonalReviewsResponse instance,
) => <String, dynamic>{
  'offers': instance.offers.map((e) => e.toJson()).toList(),
  'fitItems': instance.fitItems.map((e) => e.toJson()).toList(),
};
