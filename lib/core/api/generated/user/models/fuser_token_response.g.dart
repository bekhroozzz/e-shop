// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fuser_token_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FuserTokenResponse _$FuserTokenResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['token'],
    disallowNullValues: const ['token', 'success'],
  );
  return FuserTokenResponse(
    token: json['token'] as String,
    success: json['success'] as bool?,
    additionalProperties:
        FuserTokenResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : FuserTokenResponse._readExtras(
            FuserTokenResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FuserTokenResponseToJson(FuserTokenResponse instance) =>
    <String, dynamic>{'token': instance.token, 'success': ?instance.success};
