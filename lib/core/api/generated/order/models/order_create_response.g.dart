// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_create_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderCreateResponse _$OrderCreateResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['url', 'order'],
    disallowNullValues: const ['url', 'order'],
  );
  return OrderCreateResponse(
    url: json['url'] as String,
    order: OrderDTO2.fromJson(json['order'] as Map<String, dynamic>),
    additionalProperties:
        OrderCreateResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderCreateResponse._readExtras(
            OrderCreateResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderCreateResponseToJson(
  OrderCreateResponse instance,
) => <String, dynamic>{'url': instance.url, 'order': instance.order.toJson()};
