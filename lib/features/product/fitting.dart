import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../web_pages.dart';

const fitPhotoBytes = 10 * 1024 * 1024;

final _photoName = RegExp(
  r'\.(jpe?g|png|webp|heif|heic)$',
  caseSensitive: false,
);

bool fitPhotoOk(String name, int bytes) =>
    _photoName.hasMatch(name) && bytes > 0 && bytes <= fitPhotoBytes;

class FitProfile {
  const FitProfile({required this.id, required this.photo});

  final String id;
  final String photo;
}

class FitJob {
  const FitJob({required this.requestId, required this.status});

  final String requestId;
  final String status;

  bool get done =>
      status == 'complete' || status == 'failed' || status == 'timeout';
}

/// `GET /api/fitting/profiles/` is a list, `{profiles}`, or one profile.
List<FitProfile> readProfiles(Object? data) {
  if (data is List) {
    return [for (final item in data) ?_profile(item)];
  }
  if (data is Map && data['profiles'] is List) {
    return readProfiles(data['profiles']);
  }
  final one = _profile(data);
  return one == null ? const [] : [one];
}

FitProfile? _profile(Object? data) {
  if (data is! Map) return null;
  final id = data['profileId'];
  if (id is! String || id.isEmpty) return null;
  final photo = data['photo'];
  return FitProfile(id: id, photo: photo is String ? photo : '');
}

FitJob? readJob(Object? data) {
  if (data is! Map) return null;
  final id = data['requestId'];
  final status = data['status'];
  if (id is! String || id.isEmpty || status is! String || status.isEmpty) {
    return null;
  }
  return FitJob(requestId: id, status: status);
}

enum FitStep { boot, upload, create, preview, processing, result }

class FittingState {
  const FittingState({
    this.open = false,
    this.step = FitStep.upload,
    this.agreed = false,
    this.busy = false,
    this.error = '',
    this.profiles = const [],
    this.profileId,
    this.productCode,
    this.preview,
    this.photo,
    this.photoName = 'photo.jpg',
    this.result,
    this.toast,
  });

  final bool open;
  final FitStep step;
  final bool agreed;
  final bool busy;
  final String error;
  final List<FitProfile> profiles;
  final String? profileId;
  final String? productCode;
  final Uint8List? preview;
  final Uint8List? photo;
  final String photoName;
  final Uint8List? result;

  /// Set when generation finishes after the sheet was closed.
  final String? toast;

  FittingState copy({
    bool? open,
    FitStep? step,
    bool? agreed,
    bool? busy,
    String? error,
    List<FitProfile>? profiles,
    String? profileId,
    String? productCode,
    Uint8List? preview,
    Uint8List? photo,
    String? photoName,
    Uint8List? result,
    String? toast,
    bool clearToast = false,
    bool clearError = false,
    bool clearPreview = false,
    bool clearPhoto = false,
  }) {
    return FittingState(
      open: open ?? this.open,
      step: step ?? this.step,
      agreed: agreed ?? this.agreed,
      busy: busy ?? this.busy,
      error: clearError ? '' : error ?? this.error,
      profiles: profiles ?? this.profiles,
      profileId: profileId ?? this.profileId,
      productCode: productCode ?? this.productCode,
      preview: clearPreview ? null : preview ?? this.preview,
      photo: clearPhoto ? null : photo ?? this.photo,
      photoName: photoName ?? this.photoName,
      result: result ?? this.result,
      toast: clearToast ? null : toast ?? this.toast,
    );
  }
}

final fittingProvider = NotifierProvider<FittingController, FittingState>(
  FittingController.new,
);

class FittingController extends Notifier<FittingState> {
  var _session = 0;

  @override
  FittingState build() => const FittingState();

  Dio get _dio => ref.read(dioProvider);

  /// Limit, then saved photos. False leaves the sheet closed.
  Future<bool> open(String productCode) async {
    final session = ++_session;
    state = FittingState(
      open: true,
      step: FitStep.boot,
      productCode: productCode,
    );
    try {
      final limit = await _dio.get<Object>(
        '/api/fitting/limit-status',
        queryParameters: {'productCode': productCode},
      );
      if (session != _session) return false;
      final body = limit.data;
      if (body is! Map || body['available'] != true) {
        state = const FittingState();
        return false;
      }
      final listed = await _dio.get<Object>('/api/fitting/profiles/');
      if (session != _session) return false;
      final profiles = readProfiles(listed.data);
      Uint8List? preview;
      if (profiles.isNotEmpty && profiles.first.photo.isNotEmpty) {
        preview = await _bytes(_dio, profiles.first.photo);
      }
      if (session != _session) return false;
      state = state.copy(
        step: profiles.isEmpty ? FitStep.upload : FitStep.preview,
        profiles: profiles,
        profileId: profiles.isEmpty ? null : profiles.first.id,
        agreed: profiles.isNotEmpty,
        preview: preview,
        clearError: true,
      );
      return true;
    } catch (_) {
      if (session == _session) state = const FittingState();
      return false;
    }
  }

  /// Hides the sheet. A generation that already started keeps polling.
  void close() {
    if (!state.open) return;
    state = state.copy(open: false, busy: false);
  }

  void agree(bool value) => state = state.copy(agreed: value);

  void dismissToast() => state = state.copy(clearToast: true);

  bool reopen() {
    if (state.result == null) return false;
    state = state.copy(
      open: true,
      step: FitStep.result,
      clearToast: true,
      clearError: true,
      busy: false,
    );
    return true;
  }

  /// A new photo on the preview replaces that profile. Otherwise it is reviewed first.
  Future<void> usePhoto(Uint8List bytes, String name) async {
    final session = _session;
    if (!fitPhotoOk(name, bytes.length)) {
      state = state.copy(
        step: FitStep.create,
        error: AppText.fittingPhotoError,
        clearPreview: true,
        clearPhoto: true,
        busy: false,
      );
      return;
    }
    final profileId = state.step == FitStep.preview ? state.profileId : null;
    if (profileId != null) {
      state = state.copy(busy: true, clearError: true);
      try {
        final saved = await _save(bytes, name, profileId);
        if (session != _session) return;
        state = state.copy(
          busy: false,
          profiles: saved.isEmpty ? state.profiles : saved,
          preview: bytes,
          photo: bytes,
          photoName: name,
        );
      } on DioException catch (error) {
        if (session != _session) return;
        state = state.copy(
          busy: false,
          step: FitStep.create,
          error: apiFailure(error).message,
        );
      }
      return;
    }
    state = state.copy(
      step: FitStep.create,
      agreed: true,
      preview: bytes,
      photo: bytes,
      photoName: name,
      clearError: true,
      busy: false,
    );
  }

  Future<void> submit() async {
    final photo = state.photo;
    final code = state.productCode;
    if (photo == null || code == null || !state.agreed || state.busy) return;
    final session = _session;
    state = state.copy(busy: true, clearError: true);
    try {
      await _dio.post<Object>('/api/fitting/user/');
      if (session != _session) return;
      final saved = await _save(photo, state.photoName, state.profileId);
      if (session != _session) return;
      final profile = saved.firstOrNull;
      if (profile == null) {
        state = state.copy(
          busy: false,
          step: FitStep.create,
          error: AppText.fittingStartError,
        );
        return;
      }
      state = state.copy(profiles: saved, profileId: profile.id);
      await _start(profile.id, code, session);
    } on DioException catch (error) {
      if (session != _session) return;
      state = state.copy(
        busy: false,
        step: FitStep.create,
        error: apiFailure(error).message,
      );
    }
  }

  Future<void> tryOn() async {
    final profileId = state.profileId;
    final code = state.productCode;
    if (profileId == null || code == null || state.busy) return;
    final session = _session;
    state = state.copy(busy: true, clearError: true);
    try {
      await _start(profileId, code, session);
    } on DioException catch (error) {
      if (session != _session) return;
      state = state.copy(
        busy: false,
        step: FitStep.processing,
        error: apiFailure(error).message,
      );
    }
  }

  void retry() {
    if (state.step == FitStep.processing) {
      state = state.copy(
        step: state.profileId == null ? FitStep.create : FitStep.preview,
        clearError: true,
        busy: false,
      );
      return;
    }
    submit();
  }

  Future<void> _start(String profileId, String code, int session) async {
    final response = await _dio.post<Object>(
      '/api/fitting/generations/',
      data: {'profileId': profileId, 'productCode': code},
    );
    if (session != _session) return;
    final job = readJob(response.data);
    if (job == null) {
      state = state.copy(
        busy: false,
        step: FitStep.processing,
        error: AppText.fittingStartError,
      );
      return;
    }
    state = state.copy(busy: false, step: FitStep.processing, clearError: true);
    if (job.done) {
      await _finish(job, session);
      return;
    }
    // shortcut: the site waits on centrifuge; poll the status route instead.
    await _poll(job.requestId, session);
  }

  Future<void> _poll(String requestId, int session) async {
    for (var i = 0; i < 45; i++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      if (session != _session) return;
      try {
        final response = await _dio.get<Object>(
          '/api/fitting/generations/${Uri.encodeComponent(requestId)}/',
        );
        if (session != _session) return;
        final job = readJob(response.data);
        if (job == null || !job.done) continue;
        await _finish(job, session);
        return;
      } catch (_) {
        // The next tick retries. A dropped response is not a failed generation.
      }
    }
    if (session != _session) return;
    _fail(AppText.fittingTimeout);
  }

  Future<void> _finish(FitJob job, int session) async {
    if (job.status != 'complete') {
      _fail(
        job.status == 'timeout'
            ? AppText.fittingTimeout
            : AppText.fittingFailed,
      );
      return;
    }
    try {
      final bytes = await _bytes(
        _dio,
        '/api/fitting/generations/${Uri.encodeComponent(job.requestId)}/download/',
      );
      if (session != _session || bytes == null) {
        if (session == _session) _fail(AppText.fittingResultError);
        return;
      }
      final watching = state.open && state.step == FitStep.processing;
      state = state.copy(
        result: bytes,
        step: watching ? FitStep.result : state.step,
        toast: watching ? null : AppText.fittingReady,
        clearToast: watching,
        clearError: true,
        busy: false,
      );
    } catch (_) {
      if (session == _session) _fail(AppText.fittingResultError);
    }
  }

  void _fail(String message) {
    final watching = state.open && state.step == FitStep.processing;
    state = state.copy(
      error: watching ? message : state.error,
      toast: watching ? null : message,
      clearToast: watching,
      busy: false,
    );
  }

  Future<List<FitProfile>> _save(
    Uint8List bytes,
    String name,
    String? profileId,
  ) async {
    final response = await _dio.post<Object>(
      '/api/fitting/profiles/',
      data: FormData.fromMap({
        'photo': MultipartFile.fromBytes(bytes, filename: name),
        'profileId': ?profileId,
      }),
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
    return readProfiles(response.data);
  }
}

Future<Uint8List?> _bytes(Dio dio, String photo) async {
  if (photo.isEmpty) return null;
  final path = photo.startsWith('http') || photo.startsWith('/')
      ? photo
      : '/$photo';
  final response = await dio.get<List<int>>(
    path,
    options: Options(
      responseType: ResponseType.bytes,
      headers: {'Accept': '*/*'},
    ),
  );
  final data = response.data;
  if (data == null || data.isEmpty) return null;
  return Uint8List.fromList(data);
}
