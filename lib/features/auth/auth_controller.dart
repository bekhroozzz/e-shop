import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/api/generated/phone_auth/models/auth_dto.dart';
import '../../core/api/generated/phone_auth/models/phone_auth_code_request.dart';
import '../../core/api/generated/phone_auth/models/phone_auth_code_request_road.dart';
import '../../web_pages.dart';

enum AuthStep { phone, code }

class AuthState {
  const AuthState({
    this.step = AuthStep.phone,
    this.digits = '',
    this.code = '',
    this.email,
    this.error,
    this.loading = false,
    this.waitSeconds = 0,
    this.waitFrom,
  });

  final AuthStep step;
  final String digits;
  final String code;
  final String? email;
  final String? error;
  final bool loading;
  final int waitSeconds;
  final DateTime? waitFrom;

  bool get phoneReady => phoneIsReady(digits);

  String get phone => '+7$digits';

  int secondsLeft([DateTime? now]) {
    final from = waitFrom;
    if (from == null || waitSeconds <= 0) return 0;
    final left =
        waitSeconds - (now ?? DateTime.now()).difference(from).inSeconds;
    return left < 0 ? 0 : left;
  }

  AuthState copyWith({
    AuthStep? step,
    String? digits,
    String? code,
    String? email,
    bool keepEmail = true,
    String? error,
    bool clearError = false,
    bool? loading,
    int? waitSeconds,
    DateTime? waitFrom,
    bool clearWait = false,
  }) {
    return AuthState(
      step: step ?? this.step,
      digits: digits ?? this.digits,
      code: code ?? this.code,
      email: keepEmail ? email ?? this.email : email,
      error: clearError ? null : error ?? this.error,
      loading: loading ?? this.loading,
      waitSeconds: clearWait ? 0 : waitSeconds ?? this.waitSeconds,
      waitFrom: clearWait ? null : waitFrom ?? this.waitFrom,
    );
  }
}

class AuthFailure {
  const AuthFailure(this.message, this.timer);

  final String message;
  final int? timer;
}

final authProvider = NotifierProvider.autoDispose<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void setDigits(String digits) {
    state = state.copyWith(digits: digits, clearError: true);
  }

  void setCode(String code) {
    state = state.copyWith(code: code, clearError: true);
  }

  void backToPhone() {
    state = state.copyWith(step: AuthStep.phone, code: '', clearError: true);
  }

  Future<void> sendCode({bool byEmail = false}) async {
    final current = state;
    if (current.loading || !current.phoneReady) return;
    if (byEmail && (current.email == null || current.email!.isEmpty)) return;
    state = current.copyWith(loading: true, clearError: true);
    try {
      final sent = await ref
          .read(idolApiProvider)
          .phoneAuth
          .postUserPhoneAuthSendCodeWithEmail(
            body: AuthDTO(
              phone: current.phone,
              duplicateByEmail: byEmail ? true : null,
            ),
          );
      if (!ref.mounted) return;
      final email = sent.email;
      state = state.copyWith(
        loading: false,
        step: AuthStep.code,
        code: '',
        email: email == null || email.isEmpty ? null : email,
        keepEmail: false,
        clearError: true,
        waitSeconds: sent.timer,
        waitFrom: DateTime.now(),
      );
    } on DioException catch (error) {
      if (!ref.mounted) return;
      _fail(error);
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, error: AppText.requestFailed);
    }
  }

  Future<bool> submitCode({required bool fromCart}) async {
    final current = state;
    if (current.loading || current.code.length != 4) return false;
    state = current.copyWith(loading: true, clearError: true);
    try {
      final session = ref.read(apiSessionProvider);
      final checked = await ref
          .read(idolApiProvider)
          .phoneAuth
          .postUserPhoneAuthCheck(
            body: PhoneAuthCodeRequest(
              phone: current.phone,
              code: int.parse(current.code),
              road: fromCart
                  ? PhoneAuthCodeRequestRoad.cart
                  : PhoneAuthCodeRequestRoad.main,
            ),
          );
      await session.writeJwt(checked.token);
      await session.writeUser(checked.user);
      if (!ref.mounted) return false;
      state = state.copyWith(loading: false);
      return true;
    } on DioException catch (error) {
      if (!ref.mounted) return false;
      _fail(error);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(loading: false, error: AppText.requestFailed);
      return false;
    }
  }

  void _fail(DioException error) {
    final failure = authFailure(error);
    final wait = failure.timer;
    state = state.copyWith(
      loading: false,
      error: failure.message,
      waitSeconds: wait != null && wait > 0 ? wait : null,
      waitFrom: wait != null && wait > 0 ? DateTime.now() : null,
    );
  }
}

bool phoneIsReady(String digits) =>
    digits.length == 10 && digits.startsWith('9');

/// National number after +7. A pasted 8/7 prefix is dropped.
String nationalDigits(String raw) {
  var digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length > 10 &&
      (digits.startsWith('7') || digits.startsWith('8'))) {
    digits = digits.substring(1);
  }
  if (digits.length > 10) digits = digits.substring(0, 10);
  return digits;
}

/// `916 123-45-67`
String formatNational(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i == 3) buffer.write(' ');
    if (i == 6 || i == 8) buffer.write('-');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String resendWaitLabel(int seconds) {
  if (seconds >= 60) {
    final minutes = (seconds / 60).ceil();
    return '${AppText.authResend}\nчерез $minutes мин.';
  }
  return '${AppText.authResend}\nчерез $seconds сек';
}

AuthFailure authFailure(DioException error) {
  final data = error.response?.data;
  final map = data is Map ? data : null;
  final message = map?['message'];
  final timer = map?['timer'];
  final parsed = error.error;
  final fallback = parsed is ApiException
      ? parsed.message
      : AppText.requestFailed;
  return AuthFailure(
    message is String && message.isNotEmpty ? message : fallback,
    timer is int ? timer : null,
  );
}
