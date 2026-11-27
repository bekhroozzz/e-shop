// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_receipt.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderReceipt _$OrderReceiptFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'title'],
    disallowNullValues: const ['id', 'title'],
  );
  return OrderReceipt(
    id: json['id'] as String,
    title: json['title'] as String,
    link: json['link'] as String?,
    additionalProperties:
        OrderReceipt._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderReceipt._readExtras(
            OrderReceipt._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderReceiptToJson(OrderReceipt instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'link': ?instance.link,
    };
