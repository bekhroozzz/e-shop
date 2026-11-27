// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mailing_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MailingUpdateRequest _$MailingUpdateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['mailings'],
    disallowNullValues: const ['mailings'],
  );
  return MailingUpdateRequest(
    mailings: (json['mailings'] as List<dynamic>)
        .map((e) => MailingRequest.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        MailingUpdateRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : MailingUpdateRequest._readExtras(
            MailingUpdateRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MailingUpdateRequestToJson(
  MailingUpdateRequest instance,
) => <String, dynamic>{
  'mailings': instance.mailings.map((e) => e.toJson()).toList(),
};
