// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_sketches_measurements_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSketchesMeasurementsResponse
_$ProductSketchesMeasurementsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['productSizeMeasures'],
    disallowNullValues: const ['productSizeMeasures'],
  );
  return ProductSketchesMeasurementsResponse(
    productSizeMeasures: (json['productSizeMeasures'] as List<dynamic>)
        .map((e) => ProductSizeMeasure.fromJson(e as Map<String, dynamic>))
        .toList(),
    dimensionGrid: json['dimensionGrid'] as Map<String, dynamic>?,
    sketchImage: json['sketchImage'] as String?,
    additionalProperties:
        ProductSketchesMeasurementsResponse._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ProductSketchesMeasurementsResponse._readExtras(
            ProductSketchesMeasurementsResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ProductSketchesMeasurementsResponseToJson(
  ProductSketchesMeasurementsResponse instance,
) => <String, dynamic>{
  'productSizeMeasures': instance.productSizeMeasures
      .map((e) => e.toJson())
      .toList(),
  'dimensionGrid': ?instance.dimensionGrid,
  'sketchImage': ?instance.sketchImage,
};
