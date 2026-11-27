// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_auth_code_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhoneAuthCodeDTO _$PhoneAuthCodeDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['phone', 'code'],
    disallowNullValues: const ['phone', 'code'],
  );
  return PhoneAuthCodeDTO(
    phone: json['phone'] as String,
    code: PhoneAuthCodeDTO._read_code(json['code']),
    additionalProperties:
        PhoneAuthCodeDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : PhoneAuthCodeDTO._readExtras(
            PhoneAuthCodeDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PhoneAuthCodeDTOToJson(PhoneAuthCodeDTO instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'code': ?PhoneAuthCodeDTO._write_code(instance.code),
    };
