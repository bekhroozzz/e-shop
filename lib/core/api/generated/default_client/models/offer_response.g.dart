// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfferResponse _$OfferResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'image', 'name', 'size', 'color', 'fit'],
    disallowNullValues: const [
      'productId',
      'image',
      'name',
      'size',
      'color',
      'fit',
      'reviews',
    ],
  );
  return OfferResponse(
    productId: OfferResponse._read_productId(json['productId']),
    image: json['image'] as String,
    name: json['name'] as String,
    size: json['size'] as String,
    color: json['color'] as String,
    fit: json['fit'] as String,
    reviews: (json['reviews'] as List<dynamic>?)
        ?.map((e) => ReviewResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        OfferResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : OfferResponse._readExtras(
            OfferResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OfferResponseToJson(OfferResponse instance) =>
    <String, dynamic>{
      'productId': ?OfferResponse._write_productId(instance.productId),
      'image': instance.image,
      'name': instance.name,
      'size': instance.size,
      'color': instance.color,
      'fit': instance.fit,
      'reviews': ?instance.reviews?.map((e) => e.toJson()).toList(),
    };
