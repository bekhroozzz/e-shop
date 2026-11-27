// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'full_basket_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FullBasketResponse _$FullBasketResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['basket'],
    disallowNullValues: const ['basket', 'success'],
  );
  return FullBasketResponse(
    basket: FullBasketDTO.fromJson(json['basket'] as Map<String, dynamic>),
    success: json['success'] as bool?,
    additionalProperties:
        FullBasketResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : FullBasketResponse._readExtras(
            FullBasketResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FullBasketResponseToJson(FullBasketResponse instance) =>
    <String, dynamic>{
      'basket': instance.basket.toJson(),
      'success': ?instance.success,
    };
