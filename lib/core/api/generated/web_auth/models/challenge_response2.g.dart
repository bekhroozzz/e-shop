// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_response2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChallengeResponse2 _$ChallengeResponse2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['challenge', 'rpId', 'timeout'],
    disallowNullValues: const ['challenge', 'rpId', 'timeout'],
  );
  return ChallengeResponse2(
    challenge: json['challenge'] as String,
    rpId: json['rpId'] as String,
    timeout: ChallengeResponse2._read_timeout(json['timeout']),
    additionalProperties:
        ChallengeResponse2._extras(json, 'additionalProperties') == null
        ? const {}
        : ChallengeResponse2._readExtras(
            ChallengeResponse2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ChallengeResponse2ToJson(ChallengeResponse2 instance) =>
    <String, dynamic>{
      'challenge': instance.challenge,
      'rpId': instance.rpId,
      'timeout': ?ChallengeResponse2._write_timeout(instance.timeout),
    };
