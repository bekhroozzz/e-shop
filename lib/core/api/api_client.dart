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
  static const cookiesKey = 'cookies';

  final FlutterSecureStorage? _storage;
  final Map<String, String> _memory = {};
  List<_Cookie>? _cookies;

  /// Moscow. The city picker will replace this.
  int locationId = 216;
  String? locationFiasId;

  /// Runs after the first user token is stored, so the guest wishlist
  /// can be copied.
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
    final previous = await readJwt();
    await _write(jwtKey, token);
    if (previous != null && previous.isNotEmpty) return;
    final hook = onAuthorized;
    if (hook == null) return;
    try {
      await hook();
    } on Object {
      // The token is saved even when the wishlist copy fails.
    }
  }

  Future<void> clearJwt() => _delete(jwtKey);

  /// Drops the access token and every cookie. The anonymous fuser token stays.
  Future<void> clearSession() async {
    await clearJwt();
    _cookies = [];
    await _delete(cookiesKey);
  }

  Future<void> storeSetCookies(Uri uri, List<String>? lines) async {
    if (lines == null || lines.isEmpty) return;
    final cookies = await _loadCookies();
    for (final line in lines) {
      final cookie = _parseSetCookie(line, uri);
      if (cookie == null) continue;
      cookies.removeWhere((item) => item.sameKey(cookie));
      if (!cookie.remove) cookies.add(cookie);
    }
    await _saveCookies(cookies);
  }

  Future<String?> cookieHeader(Uri uri) async {
    final cookies = await _loadCookies();
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final pairs = <String>[];
    var dropped = false;
    cookies.removeWhere((cookie) {
      final expired = cookie.expires != null && cookie.expires! <= now;
      if (expired) dropped = true;
      return expired;
    });
    if (dropped) await _saveCookies(cookies);
    for (final cookie in cookies) {
      if (cookie.matches(uri)) pairs.add('${cookie.name}=${cookie.value}');
    }
    if (pairs.isEmpty) return null;
    return pairs.join('; ');
  }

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

  Future<List<_Cookie>> _loadCookies() async {
    final cached = _cookies;
    if (cached != null) return cached;
    final raw = await _read(cookiesKey);
    if (raw == null || raw.isEmpty) return _cookies = [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return _cookies = [];
    final loaded = <_Cookie>[];
    for (final item in decoded) {
      if (item is! Map) continue;
      final cookie = _Cookie.fromJson(item);
      if (cookie != null) loaded.add(cookie);
    }
    return _cookies = loaded;
  }

  Future<void> _saveCookies(List<_Cookie> cookies) {
    _cookies = cookies;
    if (cookies.isEmpty) return _delete(cookiesKey);
    return _write(
      cookiesKey,
      jsonEncode([for (final cookie in cookies) cookie.toJson()]),
    );
  }
}

/// Ends the server session, then forgets the access token and cookies.
Future<void> endSession(Dio dio, ApiSession session) async {
  try {
    await dio.post<Object>(
      '/api/token/clear',
      options: Options(extra: const {'skipRefresh': true}),
    );
  } on DioException {
    // The phone still forgets the session when the network call fails.
  }
  await session.clearSession();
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
  Future<String?>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.putIfAbsent(
      'User-Location-Id',
      () => '${session.locationId}',
    );
    final cookie = await session.cookieHeader(options.uri);
    if (cookie == null) {
      options.headers.remove('Cookie');
    } else {
      options.headers['Cookie'] = cookie;
    }
    if (options.extra['skipSession'] == true) {
      handler.next(options);
      return;
    }
    await session.ensureFuser(dio);
    // Token calls authenticate with the refresh cookie, not the bearer.
    final tokenCall = options.uri.path.contains('/api/token/');
    final jwt = tokenCall ? null : await session.readJwt();
    if (jwt != null && jwt.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $jwt';
    } else {
      options.headers.remove('Authorization');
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
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    await session.storeSetCookies(
      response.requestOptions.uri,
      response.headers.map['set-cookie'],
    );
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    await session.storeSetCookies(
      err.requestOptions.uri,
      err.response?.headers.map['set-cookie'],
    );
    final path = err.requestOptions.uri.path;
    final canRefresh =
        err.response?.statusCode == 401 &&
        err.requestOptions.extra['refreshed'] != true &&
        err.requestOptions.extra['skipRefresh'] != true &&
        !path.contains('/api/token/');
    if (canRefresh) {
      final token = await _refresh();
      if (token != null && token.isNotEmpty) {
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

  Future<String?> _refresh() {
    final current = _refreshing;
    if (current != null) return current;
    final run = _refreshOnce();
    _refreshing = run;
    return run.whenComplete(() {
      if (identical(_refreshing, run)) _refreshing = null;
    });
  }

  Future<String?> _refreshOnce() async {
    try {
      final response = await dio.get<Object>(
        '/api/token/refresh',
        options: Options(extra: const {'refreshed': true}),
      );
      final data = response.data;
      final token = data is Map ? data['token'] : null;
      if (token is! String || token.isEmpty) return null;
      await session.writeJwt(token);
      return token;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 400 || status == 401) await session.clearSession();
      return null;
    }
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

// shortcut: expiry uses Max-Age only, upgrade if a cookie is cleared with Expires alone.
_Cookie? _parseSetCookie(String line, Uri uri) {
  final parts = line.split(';');
  if (parts.isEmpty) return null;
  final first = parts.first.trim();
  final eq = first.indexOf('=');
  if (eq <= 0) return null;
  final name = first.substring(0, eq).trim();
  final value = first.substring(eq + 1).trim();
  if (name.isEmpty) return null;

  var path = '/';
  String? domain;
  int? maxAge;
  var secure = false;
  for (final raw in parts.skip(1)) {
    final item = raw.trim();
    if (item.isEmpty) continue;
    final split = item.indexOf('=');
    final key = (split == -1 ? item : item.substring(0, split))
        .trim()
        .toLowerCase();
    final attr = split == -1 ? '' : item.substring(split + 1).trim();
    if (key == 'path' && attr.isNotEmpty) path = attr;
    if (key == 'domain') {
      final bare = attr.replaceFirst(RegExp(r'^\.'), '').toLowerCase();
      if (bare.isNotEmpty) domain = bare;
    }
    if (key == 'secure') secure = true;
    if (key == 'max-age') maxAge = int.tryParse(attr);
  }
  return _Cookie(
    name: name,
    value: value,
    path: path,
    host: uri.host,
    domain: domain,
    expires: maxAge != null && maxAge > 0
        ? DateTime.now().millisecondsSinceEpoch ~/ 1000 + maxAge
        : null,
    secure: secure,
    remove: maxAge != null && maxAge <= 0,
  );
}

class _Cookie {
  const _Cookie({
    required this.name,
    required this.value,
    required this.path,
    required this.host,
    required this.secure,
    this.domain,
    this.expires,
    this.remove = false,
  });

  final String name;
  final String value;
  final String path;
  final String host;
  final String? domain;
  final int? expires;
  final bool secure;
  final bool remove;

  bool sameKey(_Cookie other) {
    return name == other.name &&
        path == other.path &&
        (domain ?? host) == (other.domain ?? other.host);
  }

  bool matches(Uri uri) {
    if (secure && uri.scheme != 'https') return false;
    final hostName = uri.host.toLowerCase();
    final scoped = domain;
    if (scoped != null) {
      if (hostName != scoped && !hostName.endsWith('.$scoped')) return false;
    } else if (hostName != host.toLowerCase()) {
      return false;
    }
    final requestPath = uri.path.isEmpty ? '/' : uri.path;
    if (path == '/') return true;
    if (requestPath == path) return true;
    final prefix = path.endsWith('/') ? path : '$path/';
    return requestPath.startsWith(prefix);
  }

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'value': value,
      'path': path,
      'host': host,
      'domain': domain,
      'expires': expires,
      'secure': secure,
    };
  }

  static _Cookie? fromJson(Map<dynamic, dynamic> json) {
    final name = json['name'];
    final value = json['value'];
    final host = json['host'];
    if (name is! String || value is! String || host is! String) return null;
    final domain = json['domain'];
    final expires = json['expires'];
    final path = json['path'];
    return _Cookie(
      name: name,
      value: value,
      path: path is String && path.isNotEmpty ? path : '/',
      host: host,
      domain: domain is String && domain.isNotEmpty ? domain : null,
      expires: expires is int ? expires : null,
      secure: json['secure'] == true,
    );
  }
}
