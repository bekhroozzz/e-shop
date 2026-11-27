// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FavoriteProduct _$FavoriteProductFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'date'],
    disallowNullValues: const ['productId', 'date'],
  );
  return FavoriteProduct(
    productId: FavoriteProduct._read_productId(json['productId']),
    date: FavoriteProduct._read_date(json['date']),
    additionalProperties:
        FavoriteProduct._extras(json, 'additionalProperties') == null
        ? const {}
        : FavoriteProduct._readExtras(
            FavoriteProduct._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FavoriteProductToJson(FavoriteProduct instance) =>
    <String, dynamic>{
      'productId': ?FavoriteProduct._write_productId(instance.productId),
      'date': ?FavoriteProduct._write_date(instance.date),
    };
