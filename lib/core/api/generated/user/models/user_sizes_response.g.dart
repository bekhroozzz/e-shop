// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_sizes_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSizesResponse _$UserSizesResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['shoeSizes', 'clothingSizes'],
    disallowNullValues: const ['shoeSizes', 'clothingSizes'],
  );
  return UserSizesResponse(
    shoeSizes: Map<String, String>.from(json['shoeSizes'] as Map),
    clothingSizes: Map<String, String>.from(json['clothingSizes'] as Map),
    additionalProperties:
        UserSizesResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserSizesResponse._readExtras(
            UserSizesResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserSizesResponseToJson(UserSizesResponse instance) =>
    <String, dynamic>{
      'shoeSizes': instance.shoeSizes,
      'clothingSizes': instance.clothingSizes,
    };
