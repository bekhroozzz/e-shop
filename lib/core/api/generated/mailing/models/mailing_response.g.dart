// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mailing_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MailingResponse _$MailingResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'type_name'],
    disallowNullValues: const ['id', 'name', 'type_name', 'active'],
  );
  return MailingResponse(
    id: MailingResponse._read_id(json['id']),
    name: json['name'] as String,
    typeName: json['type_name'] as String,
    active: json['active'] as bool?,
    additionalProperties:
        MailingResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : MailingResponse._readExtras(
            MailingResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MailingResponseToJson(MailingResponse instance) =>
    <String, dynamic>{
      'id': ?MailingResponse._write_id(instance.id),
      'name': instance.name,
      'type_name': instance.typeName,
      'active': ?instance.active,
    };
