// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fit_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FitItem _$FitItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'value'],
    disallowNullValues: const ['name', 'value'],
  );
  return FitItem(
    name: json['name'] as String,
    value: json['value'] as String,
    additionalProperties: FitItem._extras(json, 'additionalProperties') == null
        ? const {}
        : FitItem._readExtras(FitItem._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$FitItemToJson(FitItem instance) => <String, dynamic>{
  'name': instance.name,
  'value': instance.value,
};
