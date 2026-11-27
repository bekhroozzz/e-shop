// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'full_basket_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FullBasketDTO _$FullBasketDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'recalculated',
      'allProductCount',
      'chosenProductCount',
    ],
    disallowNullValues: const [
      'recalculated',
      'allProductCount',
      'chosenProductCount',
      'products',
      'cantBuyProducts',
      'sum',
      'chosenSum',
      'promoApplied',
      'discounts',
      'additionalInfo',
      'totalBasePrice',
      'totalDiscount',
    ],
  );
  return FullBasketDTO(
    recalculated: json['recalculated'] as bool,
    allProductCount: FullBasketDTO._read_allProductCount(
      json['allProductCount'],
    ),
    chosenProductCount: FullBasketDTO._read_chosenProductCount(
      json['chosenProductCount'],
    ),
    products: (json['products'] as List<dynamic>?)
        ?.map((e) => BasketProductDTO2.fromJson(e as Map<String, dynamic>))
        .toList(),
    cantBuyProducts: (json['cantBuyProducts'] as List<dynamic>?)
        ?.map((e) => BasketProductDTO2.fromJson(e as Map<String, dynamic>))
        .toList(),
    sum: json['sum'] as num?,
    chosenSum: json['chosenSum'] as num?,
    promoCode: json['promoCode'] as String?,
    promoStatus: json['promoStatus'] as String?,
    promoError: json['promoError'] as String?,
    promoApplied: json['promoApplied'] as bool?,
    discounts: (json['discounts'] as List<dynamic>?)
        ?.map((e) => Map<String, String>.from(e as Map))
        .toList(),
    additionalInfo: FullBasketDTO._read_additionalInfo(json['additionalInfo']),
    totalBasePrice: json['totalBasePrice'] as num?,
    totalDiscount: json['totalDiscount'] as num?,
    additionalProperties:
        FullBasketDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : FullBasketDTO._readExtras(
            FullBasketDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FullBasketDTOToJson(
  FullBasketDTO instance,
) => <String, dynamic>{
  'recalculated': instance.recalculated,
  'allProductCount': ?FullBasketDTO._write_allProductCount(
    instance.allProductCount,
  ),
  'chosenProductCount': ?FullBasketDTO._write_chosenProductCount(
    instance.chosenProductCount,
  ),
  'products': ?instance.products?.map((e) => e.toJson()).toList(),
  'cantBuyProducts': ?instance.cantBuyProducts?.map((e) => e.toJson()).toList(),
  'sum': ?instance.sum,
  'chosenSum': ?instance.chosenSum,
  'promoCode': ?instance.promoCode,
  'promoStatus': ?instance.promoStatus,
  'promoError': ?instance.promoError,
  'promoApplied': ?instance.promoApplied,
  'discounts': ?instance.discounts,
  'additionalInfo': ?FullBasketDTO._write_additionalInfo(
    instance.additionalInfo,
  ),
  'totalBasePrice': ?instance.totalBasePrice,
  'totalDiscount': ?instance.totalDiscount,
};
