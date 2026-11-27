// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_recommended_sizes_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRecommendedSizesResponse _$UserRecommendedSizesResponseFromJson(
  Map<String, dynamic> json,
) => UserRecommendedSizesResponse(
  recShoeSize: json['recShoeSize'] as String?,
  recClothingSize: json['recClothingSize'] as String?,
  additionalProperties:
      UserRecommendedSizesResponse._extras(json, 'additionalProperties') == null
      ? const {}
      : UserRecommendedSizesResponse._readExtras(
          UserRecommendedSizesResponse._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$UserRecommendedSizesResponseToJson(
  UserRecommendedSizesResponse instance,
) => <String, dynamic>{
  'recShoeSize': ?instance.recShoeSize,
  'recClothingSize': ?instance.recClothingSize,
};
