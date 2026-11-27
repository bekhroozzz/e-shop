// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'city.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

City _$CityFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'elementId',
      'name',
      'locationName',
      'region',
      'sort',
    ],
    disallowNullValues: const [
      'id',
      'elementId',
      'name',
      'locationName',
      'region',
      'sort',
      'additionalInfo',
    ],
  );
  return City(
    id: City._read_id(json['id']),
    elementId: City._read_elementId(json['elementId']),
    name: json['name'] as String,
    locationName: json['locationName'] as String,
    region: json['region'] as String,
    sort: City._read_sort(json['sort']),
    xmlId: json['xmlId'] as String?,
    timezone: json['timezone'] as String?,
    additionalInfo: City._read_additionalInfo(json['additionalInfo']),
    fias: json['fias'] as String?,
    additionalProperties: City._extras(json, 'additionalProperties') == null
        ? const {}
        : City._readExtras(City._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$CityToJson(City instance) => <String, dynamic>{
  'id': ?City._write_id(instance.id),
  'elementId': ?City._write_elementId(instance.elementId),
  'name': instance.name,
  'locationName': instance.locationName,
  'region': instance.region,
  'sort': ?City._write_sort(instance.sort),
  'xmlId': ?instance.xmlId,
  'timezone': ?instance.timezone,
  'additionalInfo': ?City._write_additionalInfo(instance.additionalInfo),
  'fias': ?instance.fias,
};
