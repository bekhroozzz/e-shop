// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeat_order_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeatOrderRequest _$RepeatOrderRequestFromJson(Map<String, dynamic> json) =>
    RepeatOrderRequest(
      confirm: json['confirm'] as bool?,
      additionalProperties:
          RepeatOrderRequest._extras(json, 'additionalProperties') == null
          ? const {}
          : RepeatOrderRequest._readExtras(
              RepeatOrderRequest._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$RepeatOrderRequestToJson(RepeatOrderRequest instance) =>
    <String, dynamic>{'confirm': ?instance.confirm};
