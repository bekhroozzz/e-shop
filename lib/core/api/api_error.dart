import 'dart:convert';

import 'package:dio/dio.dart';

import '../../web_pages.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.fields = const {}});

  final String message;
  final int? statusCode;
  final Map<String, String> fields;

  @override
  String toString() => message;
}

/// The interceptor puts the parsed [ApiException] into `DioException.error`.
ApiException apiFailure(DioException error) {
  final parsed = error.error;
  return parsed is ApiException
      ? parsed
      : const ApiException(AppText.requestFailed);
}

/// Reads `message` and `errors[].property` / `errors[].error`.
/// Other shapes stay unread.
ApiException readApiError(
  Object? body, {
  int? statusCode,
  String fallback = AppText.requestFailed,
}) {
  final data = _object(body);
  final fields = <String, String>{};
  final errors = data?['errors'];
  if (errors is List) {
    for (final item in errors) {
      if (item is! Map) continue;
      final property = item['property'];
      final error = item['error'];
      if (property is String && error is String) fields[property] = error;
    }
  }
  final message = data?['message'];
  // 5xx text is shown only when Russian: English is a raw server error.
  final readable =
      message is String &&
      message.isNotEmpty &&
      ((statusCode ?? 0) < 500 || _cyrillic.hasMatch(message));
  return ApiException(
    readable ? message : fallback,
    statusCode: statusCode,
    fields: fields,
  );
}

final _cyrillic = RegExp('[а-яА-ЯёЁ]');

Map<String, Object?>? _object(Object? body) {
  if (body is Map) {
    return body.map((key, value) => MapEntry(key.toString(), value));
  }
  if (body is! String || body.isEmpty) return null;
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }
  } on FormatException {
    return null;
  }
  return null;
}
