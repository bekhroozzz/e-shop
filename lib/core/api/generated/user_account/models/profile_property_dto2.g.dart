// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_property_dto2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfilePropertyDTO2 _$ProfilePropertyDTO2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code'],
    disallowNullValues: const ['code'],
  );
  return ProfilePropertyDTO2(
    code: json['code'] as String,
    value: !json.containsKey('value')
        ? null
        : ProfilePropertyDTO2._read_value(json['value']),
    additionalProperties:
        ProfilePropertyDTO2._extras(json, 'additionalProperties') == null
        ? const {}
        : ProfilePropertyDTO2._readExtras(
            ProfilePropertyDTO2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProfilePropertyDTO2ToJson(
  ProfilePropertyDTO2 instance,
) => <String, dynamic>{
  'code': instance.code,
  if (instance.value case final $value?)
    'value': ProfilePropertyDTO2._write_value($value),
};
