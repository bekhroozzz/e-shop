// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_repeat_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderRepeatResponse _$OrderRepeatResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['products', 'message', 'redirect'],
    disallowNullValues: const ['message', 'redirect'],
  );
  return OrderRepeatResponse(
    products: OrderRepeatResponse._read_products(json['products']),
    message: json['message'] as String,
    redirect: json['redirect'] as bool,
    additionalProperties:
        OrderRepeatResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderRepeatResponse._readExtras(
            OrderRepeatResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderRepeatResponseToJson(
  OrderRepeatResponse instance,
) => <String, dynamic>{
  'products': OrderRepeatResponse._write_products(instance.products),
  'message': instance.message,
  'redirect': instance.redirect,
};
