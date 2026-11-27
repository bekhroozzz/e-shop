// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_dimension_grid_grid_item_measures_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogDimensionGridGridItemMeasuresItem
_$CatalogDimensionGridGridItemMeasuresItemFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['name', 'value']);
  return CatalogDimensionGridGridItemMeasuresItem(
    name: json['name'] as String?,
    value: json['value'] as String?,
    additionalProperties:
        CatalogDimensionGridGridItemMeasuresItem._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : CatalogDimensionGridGridItemMeasuresItem._readExtras(
            CatalogDimensionGridGridItemMeasuresItem._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$CatalogDimensionGridGridItemMeasuresItemToJson(
  CatalogDimensionGridGridItemMeasuresItem instance,
) => <String, dynamic>{'name': ?instance.name, 'value': ?instance.value};
