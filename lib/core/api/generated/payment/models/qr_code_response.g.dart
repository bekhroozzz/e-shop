// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qr_code_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QrCodeResponse _$QrCodeResponseFromJson(Map<String, dynamic> json) =>
    QrCodeResponse(
      qrCodeBase64: json['qrCodeBase64'] as String?,
      additionalProperties:
          QrCodeResponse._extras(json, 'additionalProperties') == null
          ? const {}
          : QrCodeResponse._readExtras(
              QrCodeResponse._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$QrCodeResponseToJson(QrCodeResponse instance) =>
    <String, dynamic>{'qrCodeBase64': ?instance.qrCodeBase64};
