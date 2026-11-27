// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileDTO _$ProfileDTOFromJson(Map<String, dynamic> json) => ProfileDTO(
  userId: json['userId'] as String?,
  profileId: json['profileId'] as String?,
  photo: json['photo'] as String?,
  additionalProperties: ProfileDTO._extras(json, 'additionalProperties') == null
      ? const {}
      : ProfileDTO._readExtras(
          ProfileDTO._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$ProfileDTOToJson(ProfileDTO instance) =>
    <String, dynamic>{
      'userId': ?instance.userId,
      'profileId': ?instance.profileId,
      'photo': ?instance.photo,
    };
