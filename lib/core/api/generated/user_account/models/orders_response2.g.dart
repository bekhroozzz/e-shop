// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'orders_response2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrdersResponse2 _$OrdersResponse2FromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['orders', 'pagination']);
  return OrdersResponse2(
    orders: (json['orders'] as List<dynamic>?)
        ?.map((e) => OrderDTO4.fromJson(e as Map<String, dynamic>))
        .toList(),
    pagination: json['pagination'] == null
        ? null
        : PaginationOrdersResponse.fromJson(
            json['pagination'] as Map<String, dynamic>,
          ),
    additionalProperties:
        OrdersResponse2._extras(json, 'additionalProperties') == null
        ? const {}
        : OrdersResponse2._readExtras(
            OrdersResponse2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrdersResponse2ToJson(OrdersResponse2 instance) =>
    <String, dynamic>{
      'orders': ?instance.orders?.map((e) => e.toJson()).toList(),
      'pagination': ?instance.pagination?.toJson(),
    };
