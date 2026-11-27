// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dax_history_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DAXHistoryRecord _$DAXHistoryRecordFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'points'],
    disallowNullValues: const ['title', 'points'],
  );
  return DAXHistoryRecord(
    title: json['title'] as String,
    date: DAXHistoryRecord._read_date(json['date']),
    points: json['points'] as num,
    expirationDate: DAXHistoryRecord._read_expirationDate(
      json['expirationDate'],
    ),
    additionalProperties:
        DAXHistoryRecord._extras(json, 'additionalProperties') == null
        ? const {}
        : DAXHistoryRecord._readExtras(
            DAXHistoryRecord._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DAXHistoryRecordToJson(DAXHistoryRecord instance) =>
    <String, dynamic>{
      'title': instance.title,
      'date': ?DAXHistoryRecord._write_date(instance.date),
      'points': instance.points,
      'expirationDate': ?DAXHistoryRecord._write_expirationDate(
        instance.expirationDate,
      ),
    };
