// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_delivery_info_courier_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CourierInfo _$CourierInfoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'address',
      'deliveryDate',
      'deliveryDayOfWeek',
      'deliveryTime',
      'deliveryNote',
    ],
    disallowNullValues: const [
      'address',
      'deliveryDate',
      'deliveryDayOfWeek',
      'deliveryTime',
      'deliveryNote',
    ],
  );
  return CourierInfo(
    address: json['address'] as String,
    deliveryDate: json['deliveryDate'] as String,
    deliveryDayOfWeek: json['deliveryDayOfWeek'] as String,
    deliveryTime: json['deliveryTime'] as String,
    deliveryNote: json['deliveryNote'] as String,
    additionalProperties:
        CourierInfo._extras(json, 'additionalProperties') == null
        ? const {}
        : CourierInfo._readExtras(
            CourierInfo._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CourierInfoToJson(CourierInfo instance) =>
    <String, dynamic>{
      'address': instance.address,
      'deliveryDate': instance.deliveryDate,
      'deliveryDayOfWeek': instance.deliveryDayOfWeek,
      'deliveryTime': instance.deliveryTime,
      'deliveryNote': instance.deliveryNote,
    };
