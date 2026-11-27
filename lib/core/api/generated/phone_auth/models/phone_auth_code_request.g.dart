// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_auth_code_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhoneAuthCodeRequest _$PhoneAuthCodeRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['phone', 'code'],
    disallowNullValues: const ['phone', 'code', 'road'],
  );
  return PhoneAuthCodeRequest(
    phone: json['phone'] as String,
    code: PhoneAuthCodeRequest._read_code(json['code']),
    road: PhoneAuthCodeRequest._read_road(json['road']),
    additionalProperties:
        PhoneAuthCodeRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : PhoneAuthCodeRequest._readExtras(
            PhoneAuthCodeRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PhoneAuthCodeRequestToJson(
  PhoneAuthCodeRequest instance,
) => <String, dynamic>{
  'phone': instance.phone,
  'code': ?PhoneAuthCodeRequest._write_code(instance.code),
  'road': ?PhoneAuthCodeRequest._write_road(instance.road),
};
