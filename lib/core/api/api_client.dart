import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  /// Moscow. The city picker will replace this.
  int locationId = 216;
  String? locationFiasId;

  /// The spec has `refreshTokenExpire` and no refresh call.
  /// Set this when that call is known. A 401 invokes it once.
  Future<String?> Function()? refreshJwt;

  /// Runs after a user token is stored, so the guest wishlist can be copied.
  Future<void> Function()? onAuthorized;

  Future<void>? _fuserLoad;

  /// Anonymous `POST /api/fuser` token. Login must not clear it.
  Future<void> ensureFuser(Dio dio) {
    return _fuserLoad ??= _loadFuser(dio);
  }

  Future<void> _loadFuser(Dio dio) async {
    try {
      final current = await readFuser();
      if (current != null && current.isNotEmpty && _fuserUsable(current)) {
        return;
      }
      final response = await dio.post<Object>(
        '/api/fuser',
        options: Options(extra: const {'skipSession': true}),
      );
      final data = response.data;
      final token = data is Map ? data['token'] : null;
      if (token is! String || token.isEmpty) {
        throw ApiException(AppText.requestFailed);
      }
      await writeFuser(token);
    } finally {
      _fuserLoad = null;
    }
  }

  Future<String?> readJwt() => _read(jwtKey);

  Future<void> writeJwt(String token) async {
    await _write(jwtKey, token);
    final hook = onAuthorized;
    if (hook == null) return;
    try {
      await hook();
    } on Object {
      // The token is saved even when the wishlist copy fails.
    }
  }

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

bool _fuserUsable(String token) {
  final parts = token.split('.');
  if (parts.length < 2) return true;
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final exp = jsonDecode(payload)['exp'];
    if (exp is! int) return true;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return exp > now;
  } on FormatException {
    return true;
  }
}

final apiSessionProvider = Provider<ApiSession>((ref) => ApiSession());

class AppCity {
  const AppCity({
    required this.id,
    required this.name,
    this.fias,
    this.chosen = false,
  });

  final int id;
  final String name;
  final String? fias;

  /// True after the user picks a city. Until then the product response wins.
  final bool chosen;
}

class CityController extends Notifier<AppCity> {
  @override
  AppCity build() {
    final session = ref.read(apiSessionProvider);
    return AppCity(
      id: session.locationId,
      name: 'Москва и область',
      fias: session.locationFiasId,
    );
  }

  void select({required int id, required String name, String? fias}) {
    final session = ref.read(apiSessionProvider);
    session.locationId = id;
    session.locationFiasId = fias;
    state = AppCity(id: id, name: name, fias: fias, chosen: true);
  }
}

final cityProvider = NotifierProvider<CityController, AppCity>(
  CityController.new,
);

final dioProvider = Provider<Dio>((ref) {
  return buildDio(ref.watch(apiSessionProvider));
});

final idolApiProvider = Provider<IdolApi>((ref) {
  return IdolApi(ref.watch(dioProvider));
});

Dio buildDio(ApiSession session, {String? baseUrl}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
  dio.interceptors.add(_SessionInterceptor(session, dio));
  return dio;
}

class _SessionInterceptor extends Interceptor {
  _SessionInterceptor(this.session, this.dio);

  final ApiSession session;
  final Dio dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.putIfAbsent(
      'User-Location-Id',
      () => '${session.locationId}',
    );
    if (options.extra['skipSession'] == true) {
      handler.next(options);
      return;
    }
    await session.ensureFuser(dio);
    // Sent once auth stores a user token.
    final jwt = await session.readJwt();
    if (jwt != null && jwt.isNotEmpty) {
      options.headers.putIfAbsent('Authorization', () => 'Bearer $jwt');
    }
    final fuser = await session.readFuser();
    if (fuser != null && fuser.isNotEmpty) {
      options.headers.putIfAbsent('Fuser-Token', () => fuser);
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
