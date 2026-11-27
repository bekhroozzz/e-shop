// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_request_payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Payment _$PaymentFromJson(Map<String, dynamic> json) => Payment(
  paymentCode: json['paymentCode'] as String?,
  cardId: json['cardId'] as String?,
  additionalProperties: Payment._extras(json, 'additionalProperties') == null
      ? const {}
      : Payment._readExtras(Payment._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$PaymentToJson(Payment instance) => <String, dynamic>{
  'paymentCode': ?instance.paymentCode,
  'cardId': ?instance.cardId,
};
