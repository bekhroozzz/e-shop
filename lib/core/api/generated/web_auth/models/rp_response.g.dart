// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rp_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RpResponse _$RpResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'id'],
    disallowNullValues: const ['name', 'id'],
  );
  return RpResponse(
    name: json['name'] as String,
    id: json['id'] as String,
    additionalProperties:
        RpResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : RpResponse._readExtras(
            RpResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RpResponseToJson(RpResponse instance) =>
    <String, dynamic>{'name': instance.name, 'id': instance.id};
