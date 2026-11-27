// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_create_request2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderCreateRequest2 _$OrderCreateRequest2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['delivery', 'customer', 'callForConfirm'],
    disallowNullValues: const [
      'delivery',
      'customer',
      'callForConfirm',
      'saveCard',
      'mailing',
      'useMyCard',
      'useLoyalty',
    ],
  );
  return OrderCreateRequest2(
    delivery: Delivery3.fromJson(json['delivery'] as Map<String, dynamic>),
    customer: Customer.fromJson(json['customer'] as Map<String, dynamic>),
    callForConfirm: json['callForConfirm'] as bool,
    payment: !json.containsKey('payment')
        ? null
        : OrderCreateRequest2._read_payment(json['payment']),
    saveCard: json['saveCard'] as bool?,
    mailing: json['mailing'] as bool?,
    useMyCard: json['useMyCard'] as bool?,
    useLoyalty: json['useLoyalty'] as bool?,
    promocode: json['promocode'] as String?,
    giftCard: !json.containsKey('giftCard')
        ? null
        : OrderCreateRequest2._read_giftCard(json['giftCard']),
    clientTimezone: json['clientTimezone'] as String?,
    additionalProperties:
        OrderCreateRequest2._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderCreateRequest2._readExtras(
            OrderCreateRequest2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderCreateRequest2ToJson(
  OrderCreateRequest2 instance,
) => <String, dynamic>{
  'delivery': instance.delivery.toJson(),
  'customer': instance.customer.toJson(),
  'callForConfirm': instance.callForConfirm,
  if (instance.payment case final $value?)
    'payment': OrderCreateRequest2._write_payment($value),
  'saveCard': ?instance.saveCard,
  'mailing': ?instance.mailing,
  'useMyCard': ?instance.useMyCard,
  'useLoyalty': ?instance.useLoyalty,
  'promocode': ?instance.promocode,
  if (instance.giftCard case final $value?)
    'giftCard': OrderCreateRequest2._write_giftCard($value),
  'clientTimezone': ?instance.clientTimezone,
};
