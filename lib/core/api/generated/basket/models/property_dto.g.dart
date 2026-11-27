// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PropertyDTO _$PropertyDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code', 'name', 'value'],
    disallowNullValues: const ['code', 'name', 'value'],
  );
  return PropertyDTO(
    code: json['code'] as String,
    name: json['name'] as String,
    value: json['value'] as String,
    additionalProperties:
        PropertyDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : PropertyDTO._readExtras(
            PropertyDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PropertyDTOToJson(PropertyDTO instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
      'value': instance.value,
    };
