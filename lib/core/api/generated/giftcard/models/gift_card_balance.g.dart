// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_balance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardBalance _$GiftCardBalanceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['amount', 'giftCardId', 'status'],
    disallowNullValues: const ['amount', 'giftCardId', 'status'],
  );
  return GiftCardBalance(
    amount: GiftCardBalance._read_amount(json['amount']),
    giftCardId: json['giftCardId'] as String,
    status: json['status'] as String,
    additionalProperties:
        GiftCardBalance._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardBalance._readExtras(
            GiftCardBalance._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardBalanceToJson(GiftCardBalance instance) =>
    <String, dynamic>{
      'amount': ?GiftCardBalance._write_amount(instance.amount),
      'giftCardId': instance.giftCardId,
      'status': instance.status,
    };
