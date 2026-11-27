import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../app_config.dart';
import '../../web_pages.dart';
import '../api/generated/idol_api.dart';
import 'api_error.dart';

class ApiSession {
  ApiSession({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  ApiSession.memory() : _storage = null;

  static const jwtKey = 'jwt';
  static const fuserKey = 'fuser';

  final FlutterSecureStorage? _storage;
  final Map<String, String> _memory = {};

  int? locationId;
  String? locationFiasId;

  /// The spec has `refreshTokenExpire` and no refresh call.
  /// Set this when that call is known. A 401 invokes it once.
  Future<String?> Function()? refreshJwt;

  Future<String?> readJwt() => _read(jwtKey);

  Future<void> writeJwt(String token) => _write(jwtKey, token);

  Future<void> clearJwt() => _delete(jwtKey);

  Future<String?> readFuser() => _read(fuserKey);

  Future<void> writeFuser(String token) => _write(fuserKey, token);

  Future<String?> _read(String key) {
    final storage = _storage;
    if (storage == null) return Future.value(_memory[key]);
    return storage.read(key: key);
  }

  Future<void> _write(String key, String value) {
    final storage = _storage;
    if (storage == null) {
      _memory[key] = value;
      return Future.value();
    }
    return storage.write(key: key, value: value);
  }

  Future<void> _delete(String key) {
    final storage = _storage;
    if (storage == null) {
      _memory.remove(key);
      return Future.value();
    }
    return storage.delete(key: key);
  }
}

Dio buildDio(ApiSession session) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
  dio.interceptors.add(_SessionInterceptor(session, dio));
  return dio;
}

IdolApi buildIdolApi(ApiSession session) => IdolApi(buildDio(session));

class _SessionInterceptor extends Interceptor {
  _SessionInterceptor(this.session, this.dio);

  final ApiSession session;
  final Dio dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final jwt = await session.readJwt();
    if (jwt != null && jwt.isNotEmpty) {
      options.headers.putIfAbsent('Authorization', () => 'Bearer $jwt');
    }
    final fuser = await session.readFuser();
    if (fuser != null && fuser.isNotEmpty) {
      options.headers.putIfAbsent('Fuser-Token', () => fuser);
    }
    final locationId = session.locationId;
    if (locationId != null) {
      options.headers.putIfAbsent('User-Location-Id', () => '$locationId');
    }
    final fias = session.locationFiasId;
    if (fias != null && fias.isNotEmpty) {
      options.headers.putIfAbsent('User-Location-Fias-Id', () => fias);
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final refresh = session.refreshJwt;
    final canRefresh =
        err.response?.statusCode == 401 &&
        refresh != null &&
        err.requestOptions.extra['refreshed'] != true;
    if (canRefresh) {
      final token = await refresh();
      if (token != null && token.isNotEmpty) {
        await session.writeJwt(token);
        final request = err.requestOptions;
        request.extra['refreshed'] = true;
        request.headers['Authorization'] = 'Bearer $token';
        try {
          handler.resolve(await dio.fetch(request));
          return;
        } on DioException catch (retry) {
          handler.reject(_withError(retry));
          return;
        }
      }
    }
    handler.reject(_withError(err));
  }

  DioException _withError(DioException err) {
    return err.copyWith(error: _exception(err));
  }

  ApiException _exception(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return ApiException(
          AppText.networkError,
          statusCode: err.response?.statusCode,
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return readApiError(
          err.response?.data,
          statusCode: err.response?.statusCode,
        );
    }
  }
}
