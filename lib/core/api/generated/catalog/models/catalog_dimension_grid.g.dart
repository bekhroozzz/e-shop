// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_dimension_grid.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogDimensionGrid _$CatalogDimensionGridFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['id', 'note', 'grid', 'measureRules'],
  );
  return CatalogDimensionGrid(
    id: CatalogDimensionGrid._read_id(json['id']),
    note: json['note'] as String?,
    grid: (json['grid'] as List<dynamic>?)
        ?.map(
          (e) =>
              CatalogDimensionGridGridItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    measureRules: (json['measureRules'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    additionalProperties:
        CatalogDimensionGrid._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogDimensionGrid._readExtras(
            CatalogDimensionGrid._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogDimensionGridToJson(
  CatalogDimensionGrid instance,
) => <String, dynamic>{
  'id': ?CatalogDimensionGrid._write_id(instance.id),
  'note': ?instance.note,
  'grid': ?instance.grid?.map((e) => e.toJson()).toList(),
  'measureRules': ?instance.measureRules,
};
