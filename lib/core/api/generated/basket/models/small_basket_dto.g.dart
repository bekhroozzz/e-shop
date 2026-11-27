// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'small_basket_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SmallBasketDTO _$SmallBasketDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['count', 'productsIds'],
    disallowNullValues: const ['count', 'productsIds'],
  );
  return SmallBasketDTO(
    count: SmallBasketDTO._read_count(json['count']),
    productsIds: json['productsIds'] as List<dynamic>,
    additionalProperties:
        SmallBasketDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : SmallBasketDTO._readExtras(
            SmallBasketDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SmallBasketDTOToJson(SmallBasketDTO instance) =>
    <String, dynamic>{
      'count': ?SmallBasketDTO._write_count(instance.count),
      'productsIds': instance.productsIds,
    };
