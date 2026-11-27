// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_dto_gift_card_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardOrder _$GiftCardOrderFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'recipientFio',
      'recipientPhone',
      'dateSend',
      'statusName',
    ],
    disallowNullValues: const [
      'recipientFio',
      'recipientPhone',
      'dateSend',
      'statusName',
    ],
  );
  return GiftCardOrder(
    recipientEmail: json['recipientEmail'] as String?,
    recipientFio: json['recipientFio'] as String,
    recipientPhone: json['recipientPhone'] as String,
    dateSend: json['dateSend'] as String,
    status: json['status'] as String?,
    statusName: json['statusName'] as String,
    additionalProperties:
        GiftCardOrder._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardOrder._readExtras(
            GiftCardOrder._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardOrderToJson(GiftCardOrder instance) =>
    <String, dynamic>{
      'recipientEmail': ?instance.recipientEmail,
      'recipientFio': instance.recipientFio,
      'recipientPhone': instance.recipientPhone,
      'dateSend': instance.dateSend,
      'status': ?instance.status,
      'statusName': instance.statusName,
    };
