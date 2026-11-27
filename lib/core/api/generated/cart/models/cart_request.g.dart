// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartRequest _$CartRequestFromJson(Map<String, dynamic> json) => CartRequest(
  promotions: !json.containsKey('promotions')
      ? null
      : CartRequest._read_promotions(json['promotions']),
  delivery: !json.containsKey('delivery')
      ? null
      : CartRequest._read_delivery(json['delivery']),
  payment: !json.containsKey('payment')
      ? null
      : CartRequest._read_payment(json['payment']),
  giftCard: !json.containsKey('giftCard')
      ? null
      : CartRequest._read_giftCard(json['giftCard']),
  additionalProperties:
      CartRequest._extras(json, 'additionalProperties') == null
      ? const {}
      : CartRequest._readExtras(
          CartRequest._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$CartRequestToJson(CartRequest instance) =>
    <String, dynamic>{
      if (instance.promotions case final $value?)
        'promotions': CartRequest._write_promotions($value),
      if (instance.delivery case final $value?)
        'delivery': CartRequest._write_delivery($value),
      if (instance.payment case final $value?)
        'payment': CartRequest._write_payment($value),
      if (instance.giftCard case final $value?)
        'giftCard': CartRequest._write_giftCard($value),
    };
