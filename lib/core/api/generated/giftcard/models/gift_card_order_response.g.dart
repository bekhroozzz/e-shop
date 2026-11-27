// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_order_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardOrderResponse _$GiftCardOrderResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['payments', 'timezones'],
    disallowNullValues: const ['payments', 'timezones'],
  );
  return GiftCardOrderResponse(
    user: !json.containsKey('user')
        ? null
        : GiftCardOrderResponse._read_user(json['user']),
    payments: (json['payments'] as List<dynamic>)
        .map((e) => Payment2.fromJson(e as Map<String, dynamic>))
        .toList(),
    timezones: (json['timezones'] as List<dynamic>)
        .map((e) => TimeZone.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        GiftCardOrderResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardOrderResponse._readExtras(
            GiftCardOrderResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardOrderResponseToJson(
  GiftCardOrderResponse instance,
) => <String, dynamic>{
  if (instance.user case final $value?)
    'user': GiftCardOrderResponse._write_user($value),
  'payments': instance.payments.map((e) => e.toJson()).toList(),
  'timezones': instance.timezones.map((e) => e.toJson()).toList(),
};
