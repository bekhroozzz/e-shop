import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/core/api/generated/loyalty/models/customer_info_response.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/profile/profile_controller.dart';
import 'package:idol/features/profile/profile_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('no token is the guest cabinet', () async {
    final container = ProviderContainer(
      overrides: [apiSessionProvider.overrideWithValue(ApiSession.memory())],
    );
    addTearDown(container.dispose);
    expect(await container.read(cabinetProvider.future), isNull);
  });

  test('launch fetches the user once and the cabinet reuses it', () async {
    final session = ApiSession.memory();
    await session.writeJwt('jwt');
    final dio = buildDio(session, baseUrl: 'https://example.test');
    final adapter = _Users();
    dio.httpClientAdapter = adapter;
    final container = ProviderContainer(
      overrides: [
        apiSessionProvider.overrideWithValue(session),
        dioProvider.overrideWithValue(dio),
      ],
    );
    addTearDown(container.dispose);

    final loaded = await container.read(sessionUserProvider.future);
    expect(loaded?.name, 'Анна');
    expect(await container.read(sessionUserProvider.future), loaded);
    expect(adapter.users, 1);

    final cabinet = await container.read(cabinetProvider.future);
    expect(cabinet?.name, 'Анна Иванова');
    expect(adapter.users, 1);
  });

  test('profile pages keep the short query', () {
    expect(profileWebLocation('Магазины', '/shops/'), contains('short=true'));
  });

  testWidgets('guest profile offers sign-in and a web page', (tester) async {
    String? opened;
    var openedCity = false;
    await tester.pumpWidget(
      _app(
        ProfileView(
          cabinet: null,
          cityName: 'Казань',
          onCity: () => openedCity = true,
          onSignIn: () {},
          onLogout: () {},
          onWeb: (title, path) => opened = path,
          onRoute: (_) {},
          onExternal: (_) {},
          onRefresh: () async {},
        ),
      ),
    );

    expect(find.text('ЛИЧНЫЙ КАБИНЕТ'), findsOneWidget);
    expect(find.text('ВОЙТИ / ЗАРЕГИСТРИРОВАТЬСЯ'), findsOneWidget);
    expect(find.text('КАЗАНЬ'), findsOneWidget);
    expect(find.text('ЛИЧНЫЕ ДАННЫЕ'), findsNothing);
    expect(find.text('МОИ ЗАКАЗЫ'), findsNothing);
    expect(find.text('РАССЫЛКИ'), findsNothing);
    expect(find.text('УВЕДОМЛЕНИЯ'), findsNothing);
    expect(find.text('ПРОГРАММА ЛОЯЛЬНОСТИ'), findsNothing);
    expect(find.text('MY CARD'), findsNothing);
    await tester.tap(find.text('КАЗАНЬ'));
    expect(openedCity, isTrue);
    await tester.tap(find.text('МАГАЗИНЫ'));
    expect(opened, '/shops/');
  });

  testWidgets('signed-in profile shows the card and logout', (tester) async {
    await tester.pumpWidget(
      _app(
        ProfileView(
          cabinet: const Cabinet(
            name: 'Анна',
            loyalty: CustomerInfoResponse(
              charge: 5,
              points: 14800,
              cardNumber: '100',
            ),
          ),
          cityName: AppText.cityMoscow,
          onCity: () {},
          onSignIn: () {},
          onLogout: () {},
          onWeb: (_, _) {},
          onRoute: (_) {},
          onExternal: (_) {},
          onRefresh: () async {},
        ),
      ),
    );

    expect(find.text('АННА'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('14 800 Б'), findsOneWidget);
    expect(find.text('ВЫЙТИ'), findsOneWidget);
    expect(find.text('ВОЙТИ / ЗАРЕГИСТРИРОВАТЬСЯ'), findsNothing);
    expect(find.text('ЛИЧНЫЕ ДАННЫЕ'), findsOneWidget);
    expect(find.text('МОИ ЗАКАЗЫ'), findsOneWidget);
    expect(find.text('РАССЫЛКИ'), findsOneWidget);
  });
}

Widget _app(Widget home) {
  return MaterialApp(theme: AppTheme.light, home: home);
}

class _Users implements HttpClientAdapter {
  var users = 0;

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
    if (path == '/api/user/current') {
      users++;
      return _json({
        'id': 1,
        'name': 'Анна',
        'lastName': 'Иванова',
        'mailing': false,
      });
    }
    return _json({'message': 'no'}, 500);
  }

  ResponseBody _json(Object body, [int status = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
