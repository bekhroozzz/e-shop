// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_payment_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderPaymentInfo _$OrderPaymentInfoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'description', 'status'],
    disallowNullValues: const ['title', 'description', 'status', 'error'],
  );
  return OrderPaymentInfo(
    title: json['title'] as String,
    description: json['description'] as String,
    status: json['status'] as String,
    card: !json.containsKey('card')
        ? null
        : OrderPaymentInfo._read_card(json['card']),
    error: json['error'] as bool?,
    additionalProperties:
        OrderPaymentInfo._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderPaymentInfo._readExtras(
            OrderPaymentInfo._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderPaymentInfoToJson(OrderPaymentInfo instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'status': instance.status,
      if (instance.card case final $value?)
        'card': OrderPaymentInfo._write_card($value),
      'error': ?instance.error,
    };
