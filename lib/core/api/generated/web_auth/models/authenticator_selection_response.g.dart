// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'authenticator_selection_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthenticatorSelectionResponse _$AuthenticatorSelectionResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'userVerification',
      'requireResidentKey',
      'residentKey',
    ],
    disallowNullValues: const [
      'userVerification',
      'requireResidentKey',
      'residentKey',
    ],
  );
  return AuthenticatorSelectionResponse(
    userVerification: json['userVerification'] as String,
    requireResidentKey: json['requireResidentKey'] as bool,
    residentKey: json['residentKey'] as String,
    additionalProperties:
        AuthenticatorSelectionResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : AuthenticatorSelectionResponse._readExtras(
            AuthenticatorSelectionResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$AuthenticatorSelectionResponseToJson(
  AuthenticatorSelectionResponse instance,
) => <String, dynamic>{
  'userVerification': instance.userVerification,
  'requireResidentKey': instance.requireResidentKey,
  'residentKey': instance.residentKey,
};
