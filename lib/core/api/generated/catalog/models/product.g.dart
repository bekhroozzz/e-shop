// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Product _$ProductFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'iblockId',
      'name',
      'code',
      'xmlId',
      'date_create',
      'timestamp_x',
      'active',
      'detailPageUrl',
    ],
    disallowNullValues: const [
      'offers',
      'prices',
      'id',
      'iblockId',
      'name',
      'code',
      'xmlId',
      'date_create',
      'timestamp_x',
      'active',
      'detailPageUrl',
      'props',
      'section',
      'parentSections',
    ],
  );
  return Product(
    offers: (json['offers'] as List<dynamic>?)
        ?.map((e) => Offer.fromJson(e as Map<String, dynamic>))
        .toList(),
    prices: Product._read_prices(json['prices']),
    id: Product._read_id(json['id']),
    iblockId: Product._read_iblockId(json['iblockId']),
    name: json['name'] as String,
    code: json['code'] as String,
    xmlId: json['xmlId'] as String,
    dateCreate: Product._read_dateCreate(json['date_create']),
    timestampX: Product._read_timestampX(json['timestamp_x']),
    active: json['active'] as bool,
    sort: Product._read_sort(json['sort']),
    detailText: json['detailText'] as String?,
    detailPageUrl: json['detailPageUrl'] as String,
    props: (json['props'] as Map<String, dynamic>?)?.map(
      (k, e) =>
          MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
    ),
    section: (json['section'] as Map<String, dynamic>?)?.map(
      (k, e) =>
          MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
    ),
    parentSections: Product._read_parentSections(json['parentSections']),
    additionalProperties: Product._extras(json, 'additionalProperties') == null
        ? const {}
        : Product._readExtras(Product._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ProductToJson(Product instance) => <String, dynamic>{
  'offers': ?instance.offers?.map((e) => e.toJson()).toList(),
  'prices': ?Product._write_prices(instance.prices),
  'id': ?Product._write_id(instance.id),
  'iblockId': ?Product._write_iblockId(instance.iblockId),
  'name': instance.name,
  'code': instance.code,
  'xmlId': instance.xmlId,
  'date_create': ?Product._write_dateCreate(instance.dateCreate),
  'timestamp_x': ?Product._write_timestampX(instance.timestampX),
  'active': instance.active,
  'sort': ?Product._write_sort(instance.sort),
  'detailText': ?instance.detailText,
  'detailPageUrl': instance.detailPageUrl,
  'props': ?instance.props,
  'section': ?instance.section,
  'parentSections': ?Product._write_parentSections(instance.parentSections),
};
