// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'choose_and_change_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChooseAndChangeRequest _$ChooseAndChangeRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['products'],
    disallowNullValues: const ['products'],
  );
  return ChooseAndChangeRequest(
    products: (json['products'] as List<dynamic>)
        .map((e) => ProductChangeRequest.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ChooseAndChangeRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ChooseAndChangeRequest._readExtras(
            ChooseAndChangeRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ChooseAndChangeRequestToJson(
  ChooseAndChangeRequest instance,
) => <String, dynamic>{
  'products': instance.products.map((e) => e.toJson()).toList(),
};
