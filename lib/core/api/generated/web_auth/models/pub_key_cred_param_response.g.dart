// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pub_key_cred_param_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PubKeyCredParamResponse _$PubKeyCredParamResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'alg'],
    disallowNullValues: const ['type', 'alg'],
  );
  return PubKeyCredParamResponse(
    type: json['type'] as String,
    alg: PubKeyCredParamResponse._read_alg(json['alg']),
    additionalProperties:
        PubKeyCredParamResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PubKeyCredParamResponse._readExtras(
            PubKeyCredParamResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PubKeyCredParamResponseToJson(
  PubKeyCredParamResponse instance,
) => <String, dynamic>{
  'type': instance.type,
  'alg': ?PubKeyCredParamResponse._write_alg(instance.alg),
};
