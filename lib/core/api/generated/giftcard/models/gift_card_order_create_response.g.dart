// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_order_create_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardOrderCreateResponse _$GiftCardOrderCreateResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'paymentInfo',
      'payed',
      'denomination',
      'payment',
      'dateSend',
      'recipient',
    ],
    disallowNullValues: const [
      'id',
      'paymentInfo',
      'payed',
      'denomination',
      'payment',
      'dateSend',
      'recipient',
    ],
  );
  return GiftCardOrderCreateResponse(
    id: json['id'] as String,
    paymentLink: json['paymentLink'] as String?,
    timer: json['timer'] as String?,
    paymentInfo: OrderPaymentInfo.fromJson(
      json['paymentInfo'] as Map<String, dynamic>,
    ),
    payed: json['payed'] as bool,
    denomination: GiftCardOrderCreateResponse._read_denomination(
      json['denomination'],
    ),
    design: !json.containsKey('design')
        ? null
        : GiftCardOrderCreateResponse._read_design(json['design']),
    payment: Payment2.fromJson(json['payment'] as Map<String, dynamic>),
    dateSend: json['dateSend'] as String,
    recipient: Customer.fromJson(json['recipient'] as Map<String, dynamic>),
    sender: !json.containsKey('sender')
        ? null
        : GiftCardOrderCreateResponse._read_sender(json['sender']),
    paymentText: json['paymentText'] as String?,
    message: json['message'] as String?,
    additionalProperties:
        GiftCardOrderCreateResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : GiftCardOrderCreateResponse._readExtras(
            GiftCardOrderCreateResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardOrderCreateResponseToJson(
  GiftCardOrderCreateResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'paymentLink': ?instance.paymentLink,
  'timer': ?instance.timer,
  'paymentInfo': instance.paymentInfo.toJson(),
  'payed': instance.payed,
  'denomination': ?GiftCardOrderCreateResponse._write_denomination(
    instance.denomination,
  ),
  if (instance.design case final $value?)
    'design': GiftCardOrderCreateResponse._write_design($value),
  'payment': instance.payment.toJson(),
  'dateSend': instance.dateSend,
  'recipient': instance.recipient.toJson(),
  if (instance.sender case final $value?)
    'sender': GiftCardOrderCreateResponse._write_sender($value),
  'paymentText': ?instance.paymentText,
  'message': ?instance.message,
};
