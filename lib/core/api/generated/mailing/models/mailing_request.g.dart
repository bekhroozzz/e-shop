// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mailing_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MailingRequest _$MailingRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'active'],
    disallowNullValues: const ['id', 'active'],
  );
  return MailingRequest(
    id: MailingRequest._read_id(json['id']),
    active: json['active'] as bool,
    additionalProperties:
        MailingRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : MailingRequest._readExtras(
            MailingRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MailingRequestToJson(MailingRequest instance) =>
    <String, dynamic>{
      'id': ?MailingRequest._write_id(instance.id),
      'active': instance.active,
    };
