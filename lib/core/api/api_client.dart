import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../app_config.dart';
import '../../web_pages.dart';
import '../api/generated/idol_api.dart';
import 'api_error.dart';

/// Keychain items stay on this device: they are not carried to a new iPhone by a backup.
const secureStorage = FlutterSecureStorage(
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  ),
);

class ApiSession {
  ApiSession({FlutterSecureStorage? storage})
    : _storage = storage ?? secureStorage;

  ApiSession.memory() : _storage = null;

  static const jwtKey = 'jwt';
  static const fuserKey = 'fuser';
  static const cookiesKey = 'cookies';
  static const userKey = 'user';
  static const cityKey = 'city';
  static const favoritesKey = 'favorites';
  static const deviceKey = 'deviceUUID';

  final FlutterSecureStorage? _storage;
  final Map<String, String> _memory = {};
  String? _deviceId;
  List<_Cookie>? _cookies;
  UserResponse? _user;

  /// Moscow until the user picks a city. A pick is kept in [cityKey].
  int locationId = 216;
  String locationName = 'Москва и область';
  String? locationFiasId;
  String locationRegion = '';
  bool locationChosen = false;

  /// First login only. A refreshed token must not run these again.
  final List<Future<void> Function()> _authorized = [];

  /// After the access token is dropped.
  final List<Future<void> Function()> _loggedOut = [];
  var _clearing = false;

  void whenAuthorized(Future<void> Function() hook) => _authorized.add(hook);

  void dropAuthorized(Future<void> Function() hook) => _authorized.remove(hook);

  void whenLoggedOut(Future<void> Function() hook) => _loggedOut.add(hook);

  void dropLoggedOut(Future<void> Function() hook) => _loggedOut.remove(hook);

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
    await _fan(_authorized);
  }

  Future<void> clearJwt() => _delete(jwtKey);

  /// Drops the access token, cookies, and cached user. The fuser token stays.
  Future<void> clearSession() async {
    await clearJwt();
    _cookies = [];
    _user = null;
    await _delete(cookiesKey);
    await _delete(userKey);
    if (_clearing) return;
    _clearing = true;
    try {
      await _fan(_loggedOut);
    } finally {
      _clearing = false;
    }
  }

  Future<void> _fan(List<Future<void> Function()> hooks) async {
    for (final hook in List<Future<void> Function()>.of(hooks)) {
      try {
        await hook();
      } on Object {
        // One listener does not undo the session change.
      }
    }
  }

  Future<UserResponse?> readUser() async {
    final cached = _user;
    if (cached != null) return cached;
    final raw = await _read(userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return _user = UserResponse.fromJson(Map<String, Object?>.from(decoded));
    } on Object {
      return null;
    }
  }

  Future<void> writeUser(UserResponse user) {
    _user = user;
    return _write(userKey, jsonEncode(user.toJson()));
  }

  /// Reads the city picked in the modal. No saved city leaves Moscow in place.
  Future<void> restoreCity() async {
    final String? raw;
    try {
      raw = await _read(cityKey);
    } on Object {
      return;
    }
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final id = decoded['id'];
      final name = decoded['name'];
      if (id is! num || name is! String || name.isEmpty) return;
      final fias = decoded['fias'];
      locationId = id.toInt();
      locationName = name;
      locationFiasId = fias is String && fias.isNotEmpty ? fias : null;
      final region = decoded['region'];
      locationRegion = region is String ? region : '';
      locationChosen = true;
    } on Object {
      return;
    }
  }

  /// Remembers the city until the user picks another one. Logout keeps it.
  Future<void> writeCity({
    required int id,
    required String name,
    String? fias,
    String region = '',
  }) {
    locationId = id;
    locationName = name;
    locationFiasId = fias != null && fias.isNotEmpty ? fias : null;
    locationRegion = region;
    locationChosen = true;
    return _write(
      cityKey,
      jsonEncode({
        'id': id,
        'name': name,
        if (locationFiasId != null) 'fias': locationFiasId,
        if (region.isNotEmpty) 'region': region,
      }),
    );
  }

  /// Guest favorites, kept until login moves them to the account.
  Future<List<int>> readFavorites() async {
    try {
      final decoded = jsonDecode(await _read(favoritesKey) ?? '');
      if (decoded is! List) return [];
      return [
        for (final id in decoded)
          if (id is int) id,
      ];
    } on Object {
      return [];
    }
  }

  Future<void> writeFavorites(List<int> ids) {
    if (ids.isEmpty) return _delete(favoritesKey);
    return _write(favoritesKey, jsonEncode(ids));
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

  /// Stable id sent as `deviceUUID`, same header the site puts on every call.
  Future<String> deviceId() async {
    final cached = _deviceId;
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final stored = await _read(deviceKey);
      if (stored != null && stored.isNotEmpty) return _deviceId = stored;
    } on Object {
      // A failed read still needs an id for this process.
    }
    final created = _randomUuid();
    _deviceId = created;
    try {
      await _write(deviceKey, created);
    } on Object {
      // The next launch creates another id if the store rejected this one.
    }
    return created;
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

/// `GET /api/user/current` when the app starts. Pull-to-refresh loads it again.
final sessionUserProvider = FutureProvider<UserResponse?>((ref) async {
  final session = ref.read(apiSessionProvider);
  final jwt = await session.readJwt();
  if (jwt == null || jwt.isEmpty) return null;
  try {
    final user = await ref.read(idolApiProvider).user.getCurrentUser();
    if ((await session.readJwt())?.isNotEmpty != true) return null;
    await session.writeUser(user);
    return user;
  } on DioException {
    return session.readUser();
  }
});

class AppCity {
  const AppCity({
    required this.id,
    required this.name,
    this.fias,
    this.region = '',
    this.chosen = false,
  });

  final int id;
  final String name;
  final String? fias;
  final String region;

  /// True after the user picks a city. Until then the product response wins.
  final bool chosen;
}

class CityController extends Notifier<AppCity> {
  @override
  AppCity build() {
    final session = ref.read(apiSessionProvider);
    return AppCity(
      id: session.locationId,
      name: session.locationName,
      fias: session.locationFiasId,
      region: session.locationRegion,
      chosen: session.locationChosen,
    );
  }

  void select({
    required int id,
    required String name,
    String? fias,
    String region = '',
  }) {
    final session = ref.read(apiSessionProvider);
    session.writeCity(id: id, name: name, fias: fias, region: region).ignore();
    state = AppCity(
      id: session.locationId,
      name: session.locationName,
      fias: session.locationFiasId,
      region: session.locationRegion,
      chosen: true,
    );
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
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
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
    options.headers['deviceUUID'] = await session.deviceId();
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
    final jwt = await session.readJwt();
    final canRefresh =
        err.response?.statusCode == 401 &&
        jwt != null &&
        jwt.isNotEmpty &&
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

String _randomUuid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
