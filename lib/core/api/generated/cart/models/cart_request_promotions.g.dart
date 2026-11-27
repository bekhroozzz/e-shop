// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_request_promotions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Promotions _$PromotionsFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['myCard', 'loyalty']);
  return Promotions(
    myCard: json['myCard'] as String?,
    loyalty: json['loyalty'] as String?,
    promoCode: json['promoCode'] as String?,
    additionalProperties:
        Promotions._extras(json, 'additionalProperties') == null
        ? const {}
        : Promotions._readExtras(
            Promotions._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PromotionsToJson(Promotions instance) =>
    <String, dynamic>{
      'myCard': ?instance.myCard,
      'loyalty': ?instance.loyalty,
      'promoCode': ?instance.promoCode,
    };
