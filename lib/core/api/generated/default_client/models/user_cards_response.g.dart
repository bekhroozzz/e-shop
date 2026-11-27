// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_cards_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserCardsResponse _$UserCardsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['cards'],
    disallowNullValues: const ['cards'],
  );
  return UserCardsResponse(
    cards: (json['cards'] as List<dynamic>)
        .map((e) => BankCard.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        UserCardsResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserCardsResponse._readExtras(
            UserCardsResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserCardsResponseToJson(UserCardsResponse instance) =>
    <String, dynamic>{'cards': instance.cards.map((e) => e.toJson()).toList()};
