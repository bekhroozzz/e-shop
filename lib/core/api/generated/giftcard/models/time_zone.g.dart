// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_zone.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimeZone _$TimeZoneFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'timezone', 'locationIds'],
    disallowNullValues: const ['name', 'timezone', 'locationIds'],
  );
  return TimeZone(
    name: json['name'] as String,
    timezone: json['timezone'] as String,
    locationIds: (json['locationIds'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties: TimeZone._extras(json, 'additionalProperties') == null
        ? const {}
        : TimeZone._readExtras(TimeZone._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$TimeZoneToJson(TimeZone instance) => <String, dynamic>{
  'name': instance.name,
  'timezone': instance.timezone,
  'locationIds': instance.locationIds,
};
