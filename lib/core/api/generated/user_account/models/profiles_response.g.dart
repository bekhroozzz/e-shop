// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profiles_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfilesResponse _$ProfilesResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['profiles', 'success']);
  return ProfilesResponse(
    profiles: (json['profiles'] as List<dynamic>?)
        ?.map((e) => ProfileDTO3.fromJson(e as Map<String, dynamic>))
        .toList(),
    success: json['success'] as bool?,
    additionalProperties:
        ProfilesResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ProfilesResponse._readExtras(
            ProfilesResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProfilesResponseToJson(ProfilesResponse instance) =>
    <String, dynamic>{
      'profiles': ?instance.profiles?.map((e) => e.toJson()).toList(),
      'success': ?instance.success,
    };
