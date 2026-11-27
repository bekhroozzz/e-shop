// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewResponse _$ReviewResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'createdAt',
      'text',
      'reply',
      'replyNew',
      'rating',
    ],
    disallowNullValues: const [
      'id',
      'createdAt',
      'text',
      'reply',
      'replyNew',
      'rating',
    ],
  );
  return ReviewResponse(
    id: ReviewResponse._read_id(json['id']),
    createdAt: json['createdAt'] as String,
    text: json['text'] as String,
    reply: json['reply'] as String,
    replyNew: json['replyNew'] as bool,
    rating: ReviewResponse._read_rating(json['rating']),
    additionalProperties:
        ReviewResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ReviewResponse._readExtras(
            ReviewResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ReviewResponseToJson(ReviewResponse instance) =>
    <String, dynamic>{
      'id': ?ReviewResponse._write_id(instance.id),
      'createdAt': instance.createdAt,
      'text': instance.text,
      'reply': instance.reply,
      'replyNew': instance.replyNew,
      'rating': ?ReviewResponse._write_rating(instance.rating),
    };
