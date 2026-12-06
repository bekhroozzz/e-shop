import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/cart/basket_controller.dart';
import 'package:idol/features/cart/cart_screen.dart';
import 'package:idol/features/cart/wishlist_controller.dart';
import 'package:idol/features/catalog/catalog_controller.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('several quantity taps leave as one sync', (tester) async {
    final api = _Api();
    await tester.pumpWidget(await _cart(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(api.syncs, isEmpty);
    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump();
    expect(api.syncs, isEmpty);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(api.syncs, hasLength(1));
    final body = jsonDecode(api.syncs.single) as Map;
    expect(body['items'], [
      {'basketId': 1, 'quantity': 4},
    ]);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('350 ₽'), findsWidgets);
  });

  testWidgets('taps during a sync wait for that response, then go together', (
    tester,
  ) async {
    final gate = Completer<void>();
    final api = _Api(holdFirst: gate);
    await tester.pumpWidget(await _cart(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(api.syncs, hasLength(1));

    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(api.syncs, hasLength(1));

    gate.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(api.syncs, hasLength(2));
    final second = jsonDecode(api.syncs.last) as Map;
    expect(second['items'], [
      {'basketId': 1, 'quantity': 4},
    ]);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('flush sends pending edits without the debounce', (tester) async {
    final api = _Api();
    await tester.pumpWidget(await _cart(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(api.syncs, isEmpty);

    var done = false;
    _basket(tester).flush().then((_) => done = true);
    await tester.pump(const Duration(milliseconds: 10));
    expect(api.syncs, hasLength(1));
    await tester.pump(const Duration(milliseconds: 10));
    expect(done, isTrue);
  });

  testWidgets('flush also waits for edits made during a sync', (tester) async {
    final gate = Completer<void>();
    final api = _Api(holdFirst: gate);
    await tester.pumpWidget(await _cart(api));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const Key('cart-plus-1')));
    await tester.pump(const Duration(milliseconds: 100));

    var done = false;
    _basket(tester).flush().then((_) => done = true);
    await tester.pump(const Duration(milliseconds: 10));
    expect(api.syncs, hasLength(1));
    expect(done, isFalse);

    gate.complete();
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 10));
    expect(api.syncs, hasLength(2));
    expect(done, isTrue);
  });

  testWidgets('an applied promo code goes with every reload', (tester) async {
    final api = _Api();
    await tester.pumpWidget(await _cart(api));
    await tester.pumpAndSettle();
    expect(api.fulls.single, isEmpty);

    _basket(tester).applyPromo('tenn');
    await tester.pumpAndSettle();
    _basket(tester).reload();
    await tester.pumpAndSettle();

    expect(api.fulls.last, {'promoCode': 'tenn'});
  });

  testWidgets('a rejected promo code is not sent again', (tester) async {
    final api = _Api();
    await tester.pumpWidget(await _cart(api));
    await tester.pumpAndSettle();

    _basket(tester).applyPromo('bad');
    await tester.pumpAndSettle();
    expect(_basket(tester).state.requireValue.promoError, isNotNull);
    _basket(tester).reload();
    await tester.pumpAndSettle();

    expect(api.fulls.last, isEmpty);
  });
}

BasketController _basket(WidgetTester tester) {
  return ProviderScope.containerOf(tester.element(find.byType(CartScreen)))
      .read(basketProvider.notifier);
}

Future<Widget> _cart(_Api api) async {
  final session = ApiSession.memory();
  await session.writeFuser('guest');
  final dio = buildDio(session, baseUrl: 'https://example.test');
  dio.httpClientAdapter = api;
  return UncontrolledProviderScope(
    container: ProviderContainer(
      overrides: [
        dioProvider.overrideWithValue(dio),
        favoriteIdsProvider.overrideWith(_EmptyFavorites.new),
        popularProvider.overrideWith((ref) async => const []),
      ],
    ),
    child: MaterialApp(theme: AppTheme.light, home: const CartScreen()),
  );
}

class _EmptyFavorites extends FavoriteController {
  @override
  Future<List<int>> build() async => const [];
}

class _Api implements HttpClientAdapter {
  _Api({this.holdFirst});

  final Completer<void>? holdFirst;
  final syncs = <String>[];
  final fulls = <Map<String, String>>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    if (path == '/api/basket/full') fulls.add(options.uri.queryParameters);
    if (path == '/api/basket/full' || path == '/api/basket/small') {
      return _json(_basket(quantity: 1, sum: 100));
    }
    if (path == '/api/basket/sync') {
      syncs.add(
        options.data is String
            ? options.data as String
            : jsonEncode(options.data),
      );
      final hold = holdFirst;
      if (hold != null && syncs.length == 1) await hold.future;
      final body = jsonDecode(syncs.last) as Map;
      final items = body['items'] as List;
      if (items.isEmpty) {
        return _json(
          _basket(
            quantity: 1,
            sum: 100,
            promoError: body['promoCode'] == 'bad' ? 'Не действителен' : null,
          ),
        );
      }
      final quantity = (items.single as Map)['quantity'] as int;
      return _json(
        _basket(quantity: quantity, sum: syncs.length == 1 ? 350 : 400),
      );
    }
    return _json({'message': 'no'}, 500);
  }

  Map<String, Object?> _basket({
    required int quantity,
    required int sum,
    String? promoError,
  }) {
    return {
      'success': true,
      'basket': {
        'sum': sum,
        'promoError': promoError,
        'products': [
          {
            'basketId': 1,
            'productId': 9,
            'price': 100,
            'basePrice': 100,
            'quantity': quantity,
            'name': 'топ',
            'picture': '',
            'canBuy': true,
            'selected': true,
            'additionalInfo': {
              'artnumber': 'A',
              'size': 'M',
              'color': 'черный',
              'limit': 10,
            },
          },
        ],
      },
    };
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
