// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_template_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogTemplateItem _$CatalogTemplateItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['view', 'productsAmount'],
    disallowNullValues: const ['view', 'productsAmount'],
  );
  return CatalogTemplateItem(
    view: json['view'] as String,
    productsAmount: CatalogTemplateItem._read_productsAmount(
      json['productsAmount'],
    ),
    additionalProperties:
        CatalogTemplateItem._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogTemplateItem._readExtras(
            CatalogTemplateItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogTemplateItemToJson(
  CatalogTemplateItem instance,
) => <String, dynamic>{
  'view': instance.view,
  'productsAmount': ?CatalogTemplateItem._write_productsAmount(
    instance.productsAmount,
  ),
};
