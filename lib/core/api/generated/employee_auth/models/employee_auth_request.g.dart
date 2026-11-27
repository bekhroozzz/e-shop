// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_auth_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeAuthRequest _$EmployeeAuthRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['phone'],
    disallowNullValues: const ['phone'],
  );
  return EmployeeAuthRequest(
    phone: json['phone'] as String,
    additionalProperties:
        EmployeeAuthRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : EmployeeAuthRequest._readExtras(
            EmployeeAuthRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$EmployeeAuthRequestToJson(
  EmployeeAuthRequest instance,
) => <String, dynamic>{'phone': instance.phone};
