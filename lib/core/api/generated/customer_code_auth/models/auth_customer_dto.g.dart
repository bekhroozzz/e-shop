// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_customer_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthCustomerDTO _$AuthCustomerDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['phone'],
    disallowNullValues: const ['phone'],
  );
  return AuthCustomerDTO(
    phone: json['phone'] as String,
    additionalProperties:
        AuthCustomerDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthCustomerDTO._readExtras(
            AuthCustomerDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthCustomerDTOToJson(AuthCustomerDTO instance) =>
    <String, dynamic>{'phone': instance.phone};
