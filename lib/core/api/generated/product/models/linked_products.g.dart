// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'linked_products.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LinkedProducts _$LinkedProductsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['linkedProducts', 'linkedColors', 'moreColors'],
    disallowNullValues: const ['linkedProducts', 'linkedColors', 'moreColors'],
  );
  return LinkedProducts(
    linkedProducts: (json['linkedProducts'] as List<dynamic>)
        .map((e) => Product2.fromJson(e as Map<String, dynamic>))
        .toList(),
    linkedColors: (json['linkedColors'] as List<dynamic>)
        .map((e) => LinkedColor.fromJson(e as Map<String, dynamic>))
        .toList(),
    moreColors: LinkedProducts._read_moreColors(json['moreColors']),
    additionalProperties:
        LinkedProducts._extras(json, 'additionalProperties') == null
        ? const {}
        : LinkedProducts._readExtras(
            LinkedProducts._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LinkedProductsToJson(LinkedProducts instance) =>
    <String, dynamic>{
      'linkedProducts': instance.linkedProducts.map((e) => e.toJson()).toList(),
      'linkedColors': instance.linkedColors.map((e) => e.toJson()).toList(),
      'moreColors': ?LinkedProducts._write_moreColors(instance.moreColors),
    };
