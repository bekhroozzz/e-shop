// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_order_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardOrderCreateRequest _$GiftCardOrderCreateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'denomination',
      'design',
      'payment',
      'dateSend',
      'recipient',
      'sendType',
    ],
    disallowNullValues: const [
      'denomination',
      'design',
      'payment',
      'dateSend',
      'recipient',
      'sendType',
    ],
  );
  return GiftCardOrderCreateRequest(
    denomination: json['denomination'] as String,
    design: GiftCardDesign.fromJson(json['design'] as Map<String, dynamic>),
    payment: Payment2.fromJson(json['payment'] as Map<String, dynamic>),
    dateSend: DateTime2.fromJson(json['dateSend'] as Map<String, dynamic>),
    recipient: Customer.fromJson(json['recipient'] as Map<String, dynamic>),
    sender: !json.containsKey('sender')
        ? null
        : GiftCardOrderCreateRequest._read_sender(json['sender']),
    message: json['message'] as String?,
    sendType: GiftCardOrderCreateRequest._read_sendType(json['sendType']),
    additionalProperties:
        GiftCardOrderCreateRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardOrderCreateRequest._readExtras(
            GiftCardOrderCreateRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardOrderCreateRequestToJson(
  GiftCardOrderCreateRequest instance,
) => <String, dynamic>{
  'denomination': instance.denomination,
  'design': instance.design.toJson(),
  'payment': instance.payment.toJson(),
  'dateSend': instance.dateSend.toJson(),
  'recipient': instance.recipient.toJson(),
  if (instance.sender case final $value?)
    'sender': GiftCardOrderCreateRequest._write_sender($value),
  'message': ?instance.message,
  'sendType': ?GiftCardOrderCreateRequest._write_sendType(instance.sendType),
};
