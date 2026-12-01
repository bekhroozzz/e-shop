import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get apiBaseUrl {
    final value = dotenv.env['API_BASE_URL']?.trim();
    if (value == null || value.isEmpty) {
      throw StateError('API_BASE_URL is not set');
    }
    return value;
  }

  /// DaData suggest token. Empty until it is set; the street field still accepts text.
  static String get dadataApiKey {
    if (!dotenv.isInitialized) return '';
    return dotenv.env['DADATA_API_KEY']?.trim() ?? '';
  }

  /// MapKit Mobile SDK key. Empty until it is set; the list still works.
  static String get yandexMapApiKey {
    if (!dotenv.isInitialized) return '';
    return dotenv.env['YANDEX_MAP_API_KEY']?.trim() ?? '';
  }
}
