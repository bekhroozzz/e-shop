// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_order_create_response_sender.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Customer _$CustomerFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['phone'],
    disallowNullValues: const ['phone', 'fio'],
  );
  return Customer(
    email: json['email'] as String?,
    phone: json['phone'] as String,
    fio: json['fio'] as String?,
    additionalProperties: Customer._extras(json, 'additionalProperties') == null
        ? const {}
        : Customer._readExtras(Customer._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$CustomerToJson(Customer instance) => <String, dynamic>{
  'email': ?instance.email,
  'phone': instance.phone,
  'fio': ?instance.fio,
};
