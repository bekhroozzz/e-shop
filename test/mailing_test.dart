import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/core/widgets/app_switch.dart';
import 'package:idol/features/profile/mailing.dart';
import 'package:idol/features/profile/mailing_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('groups email, then push, then sms', () {
    final groups = groupMailings(readMailings(_payload));
    expect(groups.map((group) => group.title), [
      'Email',
      'Push-уведомления',
      'SMS-рассылка',
    ]);
    expect(groups.first.items.map((item) => item.name), [
      'Новинки',
      'Рекомендации от стилистов',
      'Советы по уходу за изделиями',
      'Акции и специальные предложения',
      'Персональные предложения',
    ]);
    expect(groups.last.items.single.id, 10);
    expect(groups.last.items.single.active, isTrue);
  });

  test('a body that is not an object fails', () {
    expect(() => readMailings(null), throwsA(isA<ApiException>()));
  });

  test('toggle posts the changed id and a failure restores it', () async {
    final session = ApiSession.memory();
    await session.writeJwt('jwt');
    final dio = buildDio(session, baseUrl: 'https://example.test');
    final adapter = _Mail();
    dio.httpClientAdapter = adapter;
    final container = ProviderContainer(
      overrides: [
        apiSessionProvider.overrideWithValue(session),
        dioProvider.overrideWithValue(dio),
      ],
    );
    addTearDown(container.dispose);
    final kept = container.listen(mailingsProvider, (_, _) {});
    addTearDown(kept.close);

    final loaded = await container.read(mailingsProvider.future);
    expect(loaded.firstWhere((item) => item.id == 10).active, isTrue);

    expect(await container.read(mailingsProvider.notifier).toggle(10), isNull);
    expect(adapter.posts, [
      {
        'mailings': [
          {'id': 10, 'active': false},
        ],
      },
    ]);
    expect(
      container
          .read(mailingsProvider)
          .requireValue
          .firstWhere((item) => item.id == 10)
          .active,
      isFalse,
    );

    adapter.fail = true;
    final message = await container.read(mailingsProvider.notifier).toggle(10);
    expect(message, 'Нельзя');
    expect(
      container
          .read(mailingsProvider)
          .requireValue
          .firstWhere((item) => item.id == 10)
          .active,
      isFalse,
    );
  });

  testWidgets('sections and the note follow the frame', (tester) async {
    final toggled = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MailingView(
            items: const [
              MailingItem(
                id: 5,
                name: 'Новинки',
                typeName: 'Email',
                active: true,
              ),
              MailingItem(
                id: 10,
                name: 'Новости, акции и новинки',
                typeName: 'СМС',
                active: false,
              ),
            ],
            onToggle: toggled.add,
            onRefresh: () async {},
          ),
        ),
      ),
    );

    expect(find.text('EMAIL'), findsOneWidget);
    expect(find.text('SMS-РАССЫЛКА'), findsOneWidget);
    expect(find.text(AppText.mailingNote), findsOneWidget);
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch).last).on, isFalse);
    await tester.tap(find.byType(AppSwitch).last);
    expect(toggled, [10]);
  });
}

const _payload = {
  'mailings': [
    {
      'id': 10,
      'name': 'Новости, акции и новинки',
      'type_name': 'СМС',
      'active': true,
    },
    {'id': 1, 'name': 'Новинки', 'type_name': 'Push', 'active': true},
    {'id': 5, 'name': 'Новинки', 'type_name': 'Email', 'active': true},
    {
      'id': 6,
      'name': 'Рекомендации от стилистов',
      'type_name': 'Email',
      'active': true,
    },
    {
      'id': 7,
      'name': 'Советы по уходу за изделиями',
      'type_name': 'Email',
      'active': false,
    },
    {
      'id': 8,
      'name': 'Акции и специальные предложения',
      'type_name': 'Email',
      'active': false,
    },
    {
      'id': 9,
      'name': 'Персональные предложения',
      'type_name': 'Email',
      'active': false,
    },
  ],
};

class _Mail implements HttpClientAdapter {
  final posts = <Object?>[];
  var fail = false;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path == '/api/fuser') {
      return _json({'token': 'fuser', 'success': true});
    }
    if (options.uri.path != '/api/account/mailing') {
      return _json({'message': 'no'}, 500);
    }
    if (options.method == 'POST') {
      final data = options.data;
      posts.add(data is String ? jsonDecode(data) : data);
      if (fail) return _json({'message': 'Нельзя'}, 400);
    }
    final active = options.method == 'POST' ? false : true;
    return _json({
      'mailings': [
        {
          'id': 10,
          'name': 'Новости, акции и новинки',
          'type_name': 'СМС',
          'active': active,
        },
      ],
    });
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
