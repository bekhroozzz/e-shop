// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_create_request2_gift_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardRedemption _$GiftCardRedemptionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'code', 'amount'],
    disallowNullValues: const ['id', 'code', 'amount'],
  );
  return GiftCardRedemption(
    id: json['id'] as String,
    code: json['code'] as String,
    amount: GiftCardRedemption._read_amount(json['amount']),
    additionalProperties:
        GiftCardRedemption._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardRedemption._readExtras(
            GiftCardRedemption._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardRedemptionToJson(GiftCardRedemption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'amount': ?GiftCardRedemption._write_amount(instance.amount),
    };
