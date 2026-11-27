// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fast_order_delivery_interval.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FastOrderDeliveryInterval _$FastOrderDeliveryIntervalFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['start', 'end'],
    disallowNullValues: const ['start', 'end'],
  );
  return FastOrderDeliveryInterval(
    start: json['start'] as String,
    end: json['end'] as String,
    additionalProperties:
        FastOrderDeliveryInterval._extras(json, 'additionalProperties') == null
        ? const {}
        : FastOrderDeliveryInterval._readExtras(
            FastOrderDeliveryInterval._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FastOrderDeliveryIntervalToJson(
  FastOrderDeliveryInterval instance,
) => <String, dynamic>{'start': instance.start, 'end': instance.end};
