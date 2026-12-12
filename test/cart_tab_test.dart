import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/core/widgets/app_error_state.dart';
import 'package:idol/core/widgets/app_loader.dart';
import 'package:idol/core/widgets/app_tab_bar.dart';
import 'package:idol/features/cart/basket.dart';
import 'package:idol/features/cart/basket_controller.dart';
import 'package:idol/features/cart/cart_screen.dart';
import 'package:idol/features/cart/wishlist.dart';
import 'package:idol/features/cart/wishlist_controller.dart';
import 'package:idol/features/catalog/catalog_controller.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('leaving the navbar branch restores its own tab', (tester) async {
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      _app(
        ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (context, visible, child) =>
              TickerMode(enabled: visible, child: child!),
          child: const CartScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('ВИШЛИСТ'));
    await tester.pumpAndSettle();
    expect(_selected(tester, 'ВИШЛИСТ'), isTrue);

    shown.value = false;
    await tester.pump();
    shown.value = true;
    await tester.pump();

    expect(_selected(tester, 'КОРЗИНА'), isTrue);
  });

  testWidgets('tapping the open navbar branch restores its own tab', (
    tester,
  ) async {
    late ProviderContainer container;
    await tester.pumpWidget(
      _app(
        const CartScreen(wishlist: true),
        container: (value) => container = value,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('КОРЗИНА'));
    await tester.pumpAndSettle();
    expect(_selected(tester, 'КОРЗИНА'), isTrue);

    container.read(shellReselectProvider.notifier).ping();
    await tester.pump();

    expect(_selected(tester, 'ВИШЛИСТ'), isTrue);
  });

  testWidgets('opening the cart loads once, returning loads again', (
    tester,
  ) async {
    final loads = <int>[0];
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      _app(
        ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (context, visible, child) =>
              TickerMode(enabled: visible, child: child!),
          child: const CartScreen(),
        ),
        basket: () => _CountingBasket(loads),
      ),
    );
    await tester.pumpAndSettle();
    expect(loads.single, 1);

    shown.value = false;
    await tester.pump();
    shown.value = true;
    await tester.pumpAndSettle();
    expect(loads.single, 2);
  });

  testWidgets('the wishlist route does not load the full basket', (
    tester,
  ) async {
    final loads = <int>[0];
    await tester.pumpWidget(
      _app(
        const CartScreen(wishlist: true),
        basket: () => _CountingBasket(loads),
      ),
    );
    await tester.pumpAndSettle();
    expect(loads.single, 0);

    await tester.tap(find.text('КОРЗИНА'));
    await tester.pumpAndSettle();
    expect(loads.single, 1);
  });

  testWidgets('opening the wishlist loads once, returning loads again', (
    tester,
  ) async {
    final loads = <int>[0];
    final gate = Completer<void>();
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      _app(
        ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (context, visible, child) =>
              TickerMode(enabled: visible, child: child!),
          child: const CartScreen(wishlist: true),
        ),
        favorites: () => _CountingFavorites(loads, gate),
        wishlist: (ref) async {
          await ref.watch(favoriteIdsProvider.future);
          return const [WishItem(id: 7, name: 'пальто', price: 1000)];
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(loads.single, 1);
    expect(find.text('ПАЛЬТО'), findsOneWidget);

    shown.value = false;
    await tester.pump();
    shown.value = true;
    await tester.pump();
    await tester.pump();

    expect(loads.single, 2);
    expect(find.text('ПАЛЬТО'), findsOneWidget);
    expect(find.byType(AppLoader), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('ПАЛЬТО'), findsOneWidget);
  });

  testWidgets('the cart heart is filled when the color is in the wishlist', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        const CartScreen(),
        basket: _HeartBasket.new,
        favorites: () => _Ids([42728]),
        wishlist: (ref) async => const [
          WishItem(
            id: 42728,
            code: 'top',
            name: 'топ',
            sizes: [WishSize(id: 42730, name: 'M', available: true)],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('the cart heart adds and removes the color, not the size', (
    tester,
  ) async {
    final toggled = <int>[];
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        const CartScreen(),
        basket: _HeartBasket.new,
        favorites: () => _RecordingFavorites(toggled),
        wishlist: (ref) async => const [],
        dio: _dio(_ProductApi()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsNothing);

    await tester.tap(find.byKey(const Key('cart-heart-1')));
    await tester.pumpAndSettle();
    expect(toggled, [42728]);
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.tap(find.byKey(const Key('cart-heart-1')));
    await tester.pumpAndSettle();
    expect(toggled, [42728, 42728]);
    expect(find.byIcon(Icons.favorite), findsNothing);
  });

  testWidgets('a size already in the cart shows a check, the tap still adds', (
    tester,
  ) async {
    final added = <int>[];
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        const CartScreen(wishlist: true),
        favorites: _RemovableFavorites.new,
        small: () => _StockedSmall(added),
        wishlist: (ref) async {
          await ref.read(favoriteIdsProvider.future);
          return const [
            WishItem(
              id: 7,
              name: 'пальто',
              price: 1000,
              sizes: [WishSize(id: 70, name: 'S', available: true)],
            ),
            WishItem(
              id: 8,
              name: 'шарф',
              price: 500,
              sizes: [WishSize(id: 80, name: 'M', available: true)],
            ),
          ];
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(_mark(tester, 'wish-add-7'), 'assets/icons/check.svg');
    expect(_mark(tester, 'wish-add-8'), 'assets/icons/product_plus.svg');

    await tester.tap(find.byKey(const Key('wish-add-8')));
    await tester.pumpAndSettle();
    expect(find.text(AppText.chooseSize.toUpperCase()), findsOneWidget);
    await tester.tap(find.text('M'));
    await tester.pumpAndSettle();

    expect(added, [80]);
    expect(find.text('ПАЛЬТО'), findsOneWidget);
    expect(find.text('ШАРФ'), findsOneWidget);
  });

  testWidgets('a failed wishlist shows the error, not an empty list', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const CartScreen(wishlist: true),
        wishlist: (ref) async => throw ApiException('Не загрузилось'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppErrorState), findsOneWidget);
    expect(find.text('Не загрузилось'), findsOneWidget);
    expect(find.text(AppText.wishlistEmpty.toUpperCase()), findsNothing);
  });

  testWidgets('opening the cart shows the city and the first unchecked line', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const CartScreen(), basket: _Unchecked.new));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('cart-city-tip')), findsOneWidget);
    expect(find.text('Москва и область'), findsOneWidget);
    expect(find.text(AppText.chooseProduct), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('cart-choose-tip'))).width,
      lessThan(200),
    );

    await tester.tap(find.text(AppText.wishlist.toUpperCase()));
    await tester.pump();
    await tester.pump();
    expect(find.text(AppText.chooseProduct), findsNothing);
    expect(find.byKey(const Key('cart-city-tip')), findsOneWidget);

    await tester.pump(cartTipHold);
    await tester.pump();
    expect(find.byKey(const Key('cart-city-tip')), findsNothing);

    await tester.tap(find.text(AppText.cart.toUpperCase()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const Key('cart-city-tip')), findsNothing);
    expect(find.text(AppText.chooseProduct), findsOneWidget);
    final lineTopWithTip = tester.getTopLeft(find.text('ТОП')).dy;
    final tipBottom = tester
        .getBottomLeft(find.byKey(const Key('cart-choose-tip')))
        .dy;
    expect(tipBottom, lessThanOrEqualTo(lineTopWithTip));

    await tester.pump(cartTipHold);
    await tester.pump();
    expect(find.text(AppText.chooseProduct), findsNothing);
    expect(tester.getTopLeft(find.text('ТОП')).dy, lineTopWithTip);
  });
}

bool _selected(WidgetTester tester, String label) {
  final box = tester.widget<DecoratedBox>(
    find
        .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
        .first,
  );
  final decoration = box.decoration as BoxDecoration;
  return decoration.border?.bottom.color == AppColors.controlPrimary;
}

Widget _app(
  Widget home, {
  void Function(ProviderContainer container)? container,
  BasketController Function()? basket,
  FavoriteController Function()? favorites,
  SmallBasketController Function()? small,
  Future<List<WishItem>> Function(Ref ref)? wishlist,
  Dio? dio,
}) {
  final scope = ProviderContainer(
    overrides: [
      dioProvider.overrideWithValue(dio ?? _dio(_QuietApi())),
      basketProvider.overrideWith(basket ?? _EmptyBasket.new),
      smallBasketProvider.overrideWith(small ?? _EmptySmall.new),
      favoriteIdsProvider.overrideWith(favorites ?? _EmptyFavorites.new),
      if (wishlist != null) wishlistProvider.overrideWith(wishlist),
      popularProvider.overrideWith((ref) async => const []),
    ],
  );
  addTearDown(scope.dispose);
  container?.call(scope);
  return UncontrolledProviderScope(
    container: scope,
    child: MaterialApp(theme: AppTheme.light, home: home),
  );
}

class _HeartBasket extends BasketController {
  @override
  Future<BasketView> build() async => const BasketView(
    lines: [
      BasketLine(
        basketId: 1,
        productId: 42730,
        name: 'топ',
        picture: '',
        price: 1000,
        basePrice: 1000,
        quantity: 1,
        canBuy: true,
        article: 'A',
        size: 'M',
        color: 'черный',
        limit: null,
        code: 'top',
      ),
    ],
    sum: 1000,
  );

  @override
  Future<void> reload() async {}
}

class _RecordingFavorites extends FavoriteController {
  _RecordingFavorites(this.toggled);

  final List<int> toggled;

  @override
  Future<List<int>> build() async => const [];

  @override
  Future<void> toggle(int id) async {
    toggled.add(id);
    final current = state.value ?? const <int>[];
    state = AsyncData([
      if (!current.contains(id)) id,
      for (final item in current)
        if (item != id) item,
    ]);
  }
}

Dio _dio(HttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return dio;
}

class _QuietApi implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString('{}', 404, headers: _jsonHeaders);
  }
}

class _ProductApi implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode({
        'colors': [
          {'productId': 42730, 'name': 'размер', 'selected': false},
          {'productId': 42728, 'name': 'черный', 'selected': true},
        ],
      }),
      200,
      headers: _jsonHeaders,
    );
  }
}

const _jsonHeaders = {
  Headers.contentTypeHeader: [Headers.jsonContentType],
};

class _Ids extends FavoriteController {
  _Ids(this.ids);

  final List<int> ids;

  @override
  Future<List<int>> build() async => ids;
}

class _Unchecked extends BasketController {
  @override
  Future<BasketView> build() async => const BasketView(
    lines: [
      BasketLine(
        basketId: 1,
        productId: 2,
        name: 'топ',
        picture: '',
        price: 1000,
        basePrice: 1000,
        quantity: 1,
        canBuy: true,
        article: 'A',
        size: 'M',
        color: 'черный',
        limit: null,
        selected: false,
      ),
    ],
    sum: 1000,
  );

  @override
  Future<void> reload() async {}
}

class _EmptyBasket extends BasketController {
  @override
  Future<BasketView> build() async => const BasketView(lines: [], sum: 0);

  @override
  Future<void> reload() async {}
}

class _CountingBasket extends BasketController {
  _CountingBasket(this.loads);

  final List<int> loads;

  @override
  Future<BasketView> build() async {
    loads[0]++;
    return const BasketView(lines: [], sum: 0);
  }

  @override
  Future<void> reload() async {
    loads[0]++;
  }
}

String _mark(WidgetTester tester, String key) {
  final picture = tester.widget<SvgPicture>(
    find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(SvgPicture),
    ),
  );
  return (picture.bytesLoader as SvgAssetLoader).assetName;
}

class _EmptySmall extends SmallBasketController {
  @override
  Future<SmallBasket> build() async => const SmallBasket();

  @override
  Future<void> add(int productId) async {}
}

class _StockedSmall extends SmallBasketController {
  _StockedSmall(this.added);

  final List<int> added;

  @override
  Future<SmallBasket> build() async =>
      const SmallBasket(count: 1, productIds: [70]);

  @override
  Future<void> add(int productId) async {
    added.add(productId);
  }
}

class _EmptyFavorites extends FavoriteController {
  @override
  Future<List<int>> build() async => const [];
}

class _RemovableFavorites extends FavoriteController {
  @override
  Future<List<int>> build() async => const [7, 8];

  @override
  Future<void> remove(List<int> ids) async {
    state = AsyncData([
      for (final id in state.value!)
        if (!ids.contains(id)) id,
    ]);
  }
}

class _CountingFavorites extends FavoriteController {
  _CountingFavorites(this.loads, this.gate);

  final List<int> loads;
  final Completer<void> gate;

  @override
  Future<List<int>> build() async {
    loads[0]++;
    if (loads[0] > 1) await gate.future;
    return const [7];
  }
}
