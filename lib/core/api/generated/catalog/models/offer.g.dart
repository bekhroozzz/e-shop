// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Offer _$OfferFromJson(Map<String, dynamic> json) {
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
      'stocks',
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
  return Offer(
    stocks: Offer._read_stocks(json['stocks']),
    prices: Offer._read_prices(json['prices']),
    id: Offer._read_id(json['id']),
    iblockId: Offer._read_iblockId(json['iblockId']),
    name: json['name'] as String,
    code: json['code'] as String,
    xmlId: json['xmlId'] as String,
    dateCreate: Offer._read_dateCreate(json['date_create']),
    timestampX: Offer._read_timestampX(json['timestamp_x']),
    active: json['active'] as bool,
    sort: Offer._read_sort(json['sort']),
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
    parentSections: Offer._read_parentSections(json['parentSections']),
    additionalProperties: Offer._extras(json, 'additionalProperties') == null
        ? const {}
        : Offer._readExtras(Offer._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$OfferToJson(Offer instance) => <String, dynamic>{
  'stocks': ?Offer._write_stocks(instance.stocks),
  'prices': ?Offer._write_prices(instance.prices),
  'id': ?Offer._write_id(instance.id),
  'iblockId': ?Offer._write_iblockId(instance.iblockId),
  'name': instance.name,
  'code': instance.code,
  'xmlId': instance.xmlId,
  'date_create': ?Offer._write_dateCreate(instance.dateCreate),
  'timestamp_x': ?Offer._write_timestampX(instance.timestampX),
  'active': instance.active,
  'sort': ?Offer._write_sort(instance.sort),
  'detailText': ?instance.detailText,
  'detailPageUrl': instance.detailPageUrl,
  'props': ?instance.props,
  'section': ?instance.section,
  'parentSections': ?Offer._write_parentSections(instance.parentSections),
};
