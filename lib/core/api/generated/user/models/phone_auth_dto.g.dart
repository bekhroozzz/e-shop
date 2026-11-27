// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_auth_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhoneAuthDTO _$PhoneAuthDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['phone'],
    disallowNullValues: const ['phone'],
  );
  return PhoneAuthDTO(
    phone: json['phone'] as String,
    additionalProperties:
        PhoneAuthDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : PhoneAuthDTO._readExtras(
            PhoneAuthDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PhoneAuthDTOToJson(PhoneAuthDTO instance) =>
    <String, dynamic>{'phone': instance.phone};
