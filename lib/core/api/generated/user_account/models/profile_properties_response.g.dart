// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_properties_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfilePropertiesResponse _$ProfilePropertiesResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['properties', 'success']);
  return ProfilePropertiesResponse(
    properties: (json['properties'] as List<dynamic>?)
        ?.map((e) => ProfilePropertyDTO.fromJson(e as Map<String, dynamic>))
        .toList(),
    success: json['success'] as bool?,
    additionalProperties:
        ProfilePropertiesResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ProfilePropertiesResponse._readExtras(
            ProfilePropertiesResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProfilePropertiesResponseToJson(
  ProfilePropertiesResponse instance,
) => <String, dynamic>{
  'properties': ?instance.properties?.map((e) => e.toJson()).toList(),
  'success': ?instance.success,
};
