// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardProduct _$GiftCardProductFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'title',
      'description',
      'designs',
      'denominations',
      'denominationLimit',
      'barcode',
    ],
    disallowNullValues: const [
      'id',
      'title',
      'description',
      'designs',
      'denominations',
      'denominationLimit',
      'barcode',
    ],
  );
  return GiftCardProduct(
    id: GiftCardProduct._read_id(json['id']),
    title: json['title'] as String,
    description: json['description'] as String,
    designs: (json['designs'] as List<dynamic>)
        .map((e) => GiftCardDesign.fromJson(e as Map<String, dynamic>))
        .toList(),
    denominations: GiftCardProduct._read_denominations(json['denominations']),
    denominationLimit: GiftCardDenominationLimit.fromJson(
      json['denominationLimit'] as Map<String, dynamic>,
    ),
    barcode: json['barcode'] as String,
    additionalProperties:
        GiftCardProduct._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardProduct._readExtras(
            GiftCardProduct._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardProductToJson(GiftCardProduct instance) =>
    <String, dynamic>{
      'id': ?GiftCardProduct._write_id(instance.id),
      'title': instance.title,
      'description': instance.description,
      'designs': instance.designs.map((e) => e.toJson()).toList(),
      'denominations': ?GiftCardProduct._write_denominations(
        instance.denominations,
      ),
      'denominationLimit': instance.denominationLimit.toJson(),
      'barcode': instance.barcode,
    };
