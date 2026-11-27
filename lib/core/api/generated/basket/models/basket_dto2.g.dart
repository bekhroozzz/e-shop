// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'basket_dto2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BasketDTO2 _$BasketDTO2FromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['products', 'sum']);
  return BasketDTO2(
    products: (json['products'] as List<dynamic>?)
        ?.map((e) => BasketProductDTO2.fromJson(e as Map<String, dynamic>))
        .toList(),
    sum: json['sum'] as num?,
    additionalProperties:
        BasketDTO2._extras(json, 'additionalProperties') == null
        ? const {}
        : BasketDTO2._readExtras(
            BasketDTO2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BasketDTO2ToJson(BasketDTO2 instance) =>
    <String, dynamic>{
      'products': ?instance.products?.map((e) => e.toJson()).toList(),
      'sum': ?instance.sum,
    };
