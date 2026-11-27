// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_cart_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShareCartDTO _$ShareCartDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['products', 'sum', 'chosenSum'],
    disallowNullValues: const ['products', 'sum', 'chosenSum'],
  );
  return ShareCartDTO(
    products: (json['products'] as List<dynamic>)
        .map((e) => ShareCartProductDTO.fromJson(e as Map<String, dynamic>))
        .toList(),
    sum: json['sum'] as num,
    chosenSum: json['chosenSum'] as num,
    additionalProperties:
        ShareCartDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : ShareCartDTO._readExtras(
            ShareCartDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ShareCartDTOToJson(ShareCartDTO instance) =>
    <String, dynamic>{
      'products': instance.products.map((e) => e.toJson()).toList(),
      'sum': instance.sum,
      'chosenSum': instance.chosenSum,
    };
