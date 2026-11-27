// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_create_request2_payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Payment2 _$Payment2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id'],
    disallowNullValues: const ['selected', 'active'],
  );
  return Payment2(
    id: Payment2._read_id(json['id']),
    code: json['code'] as String?,
    name: json['name'] as String?,
    description: json['description'] as String?,
    shortLabel: json['shortLabel'] as String?,
    additionalInfo: Payment2._read_additionalInfo(json['additionalInfo']),
    image: json['image'] as String?,
    selected: json['selected'] as bool?,
    active: json['active'] as bool?,
    inactiveReason: json['inactiveReason'] as String?,
    additionalProperties: Payment2._extras(json, 'additionalProperties') == null
        ? const {}
        : Payment2._readExtras(Payment2._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$Payment2ToJson(Payment2 instance) => <String, dynamic>{
  'id': Payment2._write_id(instance.id),
  'code': ?instance.code,
  'name': ?instance.name,
  'description': ?instance.description,
  'shortLabel': ?instance.shortLabel,
  'additionalInfo': ?Payment2._write_additionalInfo(instance.additionalInfo),
  'image': ?instance.image,
  'selected': ?instance.selected,
  'active': ?instance.active,
  'inactiveReason': ?instance.inactiveReason,
};
