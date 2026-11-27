// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_payment_info_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankCard _$BankCardFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['cardId', 'cardName'],
    disallowNullValues: const ['cardId', 'cardName'],
  );
  return BankCard(
    systemName: json['systemName'] as String?,
    cardId: json['cardId'] as String,
    cardName: json['cardName'] as String,
    additionalProperties: BankCard._extras(json, 'additionalProperties') == null
        ? const {}
        : BankCard._readExtras(BankCard._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$BankCardToJson(BankCard instance) => <String, dynamic>{
  'systemName': ?instance.systemName,
  'cardId': instance.cardId,
  'cardName': instance.cardName,
};
