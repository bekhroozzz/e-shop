// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChallengeResponse _$ChallengeResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['challengeId', 'state', 'nonce'],
    disallowNullValues: const ['challengeId', 'state', 'nonce'],
  );
  return ChallengeResponse(
    challengeId: json['challengeId'] as String,
    state: json['state'] as String,
    nonce: json['nonce'] as String,
    codeChallenge: json['codeChallenge'] as String?,
    codeChallengeMethod: json['codeChallengeMethod'] as String?,
    additionalProperties:
        ChallengeResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ChallengeResponse._readExtras(
            ChallengeResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ChallengeResponseToJson(ChallengeResponse instance) =>
    <String, dynamic>{
      'challengeId': instance.challengeId,
      'state': instance.state,
      'nonce': instance.nonce,
      'codeChallenge': ?instance.codeChallenge,
      'codeChallengeMethod': ?instance.codeChallengeMethod,
    };
