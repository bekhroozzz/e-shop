// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'date_time2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DateTime2 _$DateTime2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['date', 'timezone'],
    disallowNullValues: const ['date', 'timezone'],
  );
  return DateTime2(
    date: json['date'] as String,
    timezone: json['timezone'] as String,
    additionalProperties:
        DateTime2._extras(json, 'additionalProperties') == null
        ? const {}
        : DateTime2._readExtras(
            DateTime2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DateTime2ToJson(DateTime2 instance) => <String, dynamic>{
  'date': instance.date,
  'timezone': instance.timezone,
};
