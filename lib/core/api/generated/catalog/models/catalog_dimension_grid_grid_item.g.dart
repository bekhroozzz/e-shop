// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_dimension_grid_grid_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogDimensionGridGridItem _$CatalogDimensionGridGridItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['sizeName', 'measures']);
  return CatalogDimensionGridGridItem(
    sizeName: json['sizeName'] as String?,
    measures: (json['measures'] as List<dynamic>?)
        ?.map(
          (e) => CatalogDimensionGridGridItemMeasuresItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    additionalProperties:
        CatalogDimensionGridGridItem._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : CatalogDimensionGridGridItem._readExtras(
            CatalogDimensionGridGridItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogDimensionGridGridItemToJson(
  CatalogDimensionGridGridItem instance,
) => <String, dynamic>{
  'sizeName': ?instance.sizeName,
  'measures': ?instance.measures?.map((e) => e.toJson()).toList(),
};
