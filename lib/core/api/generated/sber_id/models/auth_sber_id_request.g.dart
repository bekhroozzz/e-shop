// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_sber_id_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSberIdRequest _$AuthSberIdRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['challengeId', 'state', 'code'],
    disallowNullValues: const ['challengeId', 'state', 'code', 'road'],
  );
  return AuthSberIdRequest(
    challengeId: json['challengeId'] as String,
    state: json['state'] as String,
    code: json['code'] as String,
    road: json['road'] as String?,
    additionalProperties:
        AuthSberIdRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthSberIdRequest._readExtras(
            AuthSberIdRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthSberIdRequestToJson(AuthSberIdRequest instance) =>
    <String, dynamic>{
      'challengeId': instance.challengeId,
      'state': instance.state,
      'code': instance.code,
      'road': ?instance.road,
    };
