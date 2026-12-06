import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/features/cart/cart_screen.dart';
import 'package:idol/core/api/generated/phone_auth/models/auth_response.dart';
import 'package:idol/core/api/generated/phone_auth/models/code_send_success_response.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/auth/auth_controller.dart';
import 'package:idol/features/auth/auth_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('phone mask keeps ten digits after +7', () {
    expect(nationalDigits('+7 (932) 472-63-64'), '9324726364');
    expect(nationalDigits('89324726364'), '9324726364');
    expect(formatNational('9324726364'), '932 472-63-64');
    expect(phoneIsReady('9324726364'), isTrue);
    expect(phoneIsReady('1324726364'), isFalse);
    expect(phoneIsReady('932'), isFalse);
  });

  test('resend label counts seconds, then minutes', () {
    expect(resendWaitLabel(30), 'Отправить код повторно\nчерез 30 сек');
    expect(resendWaitLabel(60), 'Отправить код повторно\nчерез 1 мин.');
    expect(resendWaitLabel(3540), 'Отправить код повторно\nчерез 59 мин.');
  });

  test('code response keeps timer and email and ignores the extra code', () {
    final sent = CodeSendSuccessResponse.fromJson({
      'success': true,
      'timer': 30,
      'email': 'a******@b.ru',
      'code': 1111,
    });
    expect(sent.timer, 30);
    expect(sent.email, 'a******@b.ru');
    expect(sent.additionalProperties.containsKey('code'), isTrue);
  });

  test('auth response allows null values inside user fields', () {
    final auth = AuthResponse.fromJson({
      'isNewUser': false,
      'refreshTokenExpire': 1,
      'token': 'jwt',
      'success': true,
      'user': {
        'id': 1,
        'mailing': false,
        'fields': {'is_employee': false, 'shoe_size': null},
      },
    });
    expect(auth.token, 'jwt');
    expect(auth.user.fields?.containsKey('shoe_size'), isFalse);
    expect(auth.user.fields?.containsKey('is_employee'), isTrue);
  });

  test(
    'send starts the countdown and a bad code stays on the screen',
    () async {
      final session = ApiSession.memory();
      final dio = buildDio(session, baseUrl: 'https://example.test');
      final adapter = _AuthAdapter();
      dio.httpClientAdapter = adapter;
      final container = ProviderContainer(
        overrides: [
          apiSessionProvider.overrideWithValue(session),
          dioProvider.overrideWithValue(dio),
        ],
      );
      addTearDown(container.dispose);
      container.listen(authProvider, (_, _) {});
      final auth = container.read(authProvider.notifier);
      auth.setDigits('9324726364');

      await auth.sendCode();

      final sent = container.read(authProvider);
      expect(sent.step, AuthStep.code);
      expect(sent.email, 'a******@b.ru');
      expect(sent.secondsLeft(sent.waitFrom), 30);
      expect(adapter.bodies.single, contains('+79324726364'));

      auth.setCode('0000');
      final ok = await auth.submitCode(fromCart: false);
      expect(ok, isFalse);
      expect(container.read(authProvider).error, 'Неверный код подтверждения');
      expect(await session.readJwt(), isNull);
    },
  );

  testWidgets('send stays inactive until the phone is complete', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const AuthState()));
    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'ОТПРАВИТЬ КОД'),
    );
    expect(button.onPressed, isNull);

    await tester.enterText(find.byType(TextField), '9324726364');
    await tester.pump();
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'ОТПРАВИТЬ КОД'))
          .onPressed,
      isNotNull,
    );
    expect(find.text('Неверный номер телефона'), findsNothing);
    expect(find.text('или войти с помощью'), findsOneWidget);
  });

  testWidgets('a full number that does not start with 9 is rejected', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const AuthState(digits: '1111111111')));
    expect(find.text(AppText.authPhoneInvalid), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'ОТПРАВИТЬ КОД'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('code step shows the wait, then resend and email', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        AuthView(
          auth: const AuthState(
            step: AuthStep.code,
            email: 'a******@b.ru',
            code: '1234',
            error: 'Неверный код подтверждения',
          ),
          secondsLeft: 30,
          onDigits: (_) {},
          onCode: (_) {},
          onSend: () {},
          onResend: () {},
          onEmail: () {},
          onBack: () {},
          onClose: () {},
          onPrivacy: () {},
        ),
      ),
    );
    expect(find.text('Отправить код повторно\nчерез 30 сек'), findsOneWidget);
    expect(find.text('Неверный код подтверждения'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        AuthView(
          auth: const AuthState(step: AuthStep.code, email: 'a******@b.ru'),
          secondsLeft: 0,
          onDigits: (_) {},
          onCode: (_) {},
          onSend: () {},
          onResend: () {},
          onEmail: () {},
          onBack: () {},
          onClose: () {},
          onPrivacy: () {},
        ),
      ),
    );
    expect(find.text('Отправить код повторно'), findsOneWidget);
    expect(find.text('Отправить код на a******@b.ru'), findsOneWidget);
  });

  testWidgets('a guest reaches checkout only after auth', (tester) async {
    final session = ApiSession.memory();
    final router = _checkoutRouter(session);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('road=cart'), findsOneWidget);

    await tester.tap(find.text('road=cart'));
    await tester.pumpAndSettle();
    expect(find.text('checkout'), findsOneWidget);
  });

  testWidgets('a signed-in user opens checkout directly', (tester) async {
    final session = ApiSession.memory();
    await session.writeJwt('jwt');
    final router = _checkoutRouter(session);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('checkout'), findsOneWidget);
    expect(find.text('road=cart'), findsNothing);
  });

  testWidgets('checkout opens only after the cart edits are flushed', (
    tester,
  ) async {
    final session = ApiSession.memory();
    await session.writeJwt('jwt');
    final flush = Completer<void>();
    final router = _checkoutRouter(session, flush: () => flush.future);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('checkout'), findsNothing);

    flush.complete();
    await tester.pumpAndSettle();
    expect(find.text('checkout'), findsOneWidget);
  });
}

GoRouter _checkoutRouter(ApiSession session, {Future<void> Function()? flush}) {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => TextButton(
          onPressed: () => openCheckout(context, session, flush: flush),
          child: const Text('go'),
        ),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => TextButton(
          onPressed: () => context.pop(true),
          child: Text(state.uri.query),
        ),
      ),
      GoRoute(path: '/checkout', builder: (_, _) => const Text('checkout')),
    ],
  );
}

Widget _host(AuthState initial) {
  return _app(_AuthHost(initial: initial));
}

Widget _app(Widget home) {
  return MaterialApp(theme: AppTheme.light, home: home);
}

class _AuthHost extends StatefulWidget {
  const _AuthHost({required this.initial});

  final AuthState initial;

  @override
  State<_AuthHost> createState() => _AuthHostState();
}

class _AuthHostState extends State<_AuthHost> {
  late AuthState auth = widget.initial;

  @override
  Widget build(BuildContext context) {
    return AuthView(
      auth: auth,
      secondsLeft: 0,
      onDigits: (digits) => setState(() {
        auth = auth.copyWith(digits: digits);
      }),
      onCode: (_) {},
      onSend: () {},
      onResend: () {},
      onEmail: () {},
      onBack: () {},
      onClose: () {},
      onPrivacy: () {},
    );
  }
}

class _AuthAdapter implements HttpClientAdapter {
  final bodies = <String>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    if (path == '/api/fuser') {
      return _json({'token': 'fuser', 'success': true});
    }
    final data = options.data;
    bodies.add(data is String ? data : jsonEncode(data));
    if (path == '/api/auth/code') {
      return _json({
        'timer': 30,
        'success': true,
        'email': 'a******@b.ru',
        'code': 1111,
      });
    }
    return _json({
      'success': false,
      'message': 'Неверный код подтверждения',
    }, status: 400);
  }

  ResponseBody _json(Object body, {int status = 200}) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
