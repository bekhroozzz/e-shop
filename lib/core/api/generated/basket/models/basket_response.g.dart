// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'basket_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BasketResponse _$BasketResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['basket'],
    disallowNullValues: const ['basket', 'success'],
  );
  return BasketResponse(
    basket: BasketDTO2.fromJson(json['basket'] as Map<String, dynamic>),
    success: json['success'] as bool?,
    additionalProperties:
        BasketResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : BasketResponse._readExtras(
            BasketResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BasketResponseToJson(BasketResponse instance) =>
    <String, dynamic>{
      'basket': instance.basket.toJson(),
      'success': ?instance.success,
    };
