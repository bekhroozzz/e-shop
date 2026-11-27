// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_final_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderFinalResponse _$OrderFinalResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['button', 'order'],
    disallowNullValues: const ['button', 'order', 'additionalInfo'],
  );
  return OrderFinalResponse(
    button: Button.fromJson(json['button'] as Map<String, dynamic>),
    order: OrderDTO.fromJson(json['order'] as Map<String, dynamic>),
    paymentLink: json['paymentLink'] as String?,
    additionalInfo: json['additionalInfo'] as List<dynamic>?,
    paymentText: json['paymentText'] as String?,
    statusName: json['statusName'] as String?,
    paymentQrCodeLink: json['paymentQrCodeLink'] as String?,
    additionalProperties:
        OrderFinalResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderFinalResponse._readExtras(
            OrderFinalResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderFinalResponseToJson(OrderFinalResponse instance) =>
    <String, dynamic>{
      'button': instance.button.toJson(),
      'order': instance.order.toJson(),
      'paymentLink': ?instance.paymentLink,
      'additionalInfo': ?instance.additionalInfo,
      'paymentText': ?instance.paymentText,
      'statusName': ?instance.statusName,
      'paymentQrCodeLink': ?instance.paymentQrCodeLink,
    };
