// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mailing_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MailingListResponse _$MailingListResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['mailings']);
  return MailingListResponse(
    mailings: (json['mailings'] as List<dynamic>?)
        ?.map((e) => MailingResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        MailingListResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : MailingListResponse._readExtras(
            MailingListResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MailingListResponseToJson(
  MailingListResponse instance,
) => <String, dynamic>{
  'mailings': ?instance.mailings?.map((e) => e.toJson()).toList(),
};
