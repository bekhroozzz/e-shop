import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/widgets/app_loader.dart';
import 'package:idol/features/product/product_controller.dart';
import 'package:idol/features/product/product_page.dart';
import 'package:idol/features/product/product_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('reads the live product shape', () {
    final details = readProduct({
      'name': 'топ кроше из 100% хлопка',
      'article': 'ID6261433100',
      'description': 'Приталенный силуэт',
      'labels': ['НОВИНКА'],
      'media': {
        'images': [
          {
            'src': 'https://example.test/a.jpg',
            'srcX2': 'https://example.test/a2.jpg',
          },
        ],
      },
      'price': 8990,
      'oldPrice': 12990,
      'colors': [
        {'name': 'черный', 'hex': '#000000', 'selected': true},
      ],
      'sizes': [
        {'name': 'S', 'available': true, 'availableText': 'Последний'},
        {'name': 'M', 'available': false, 'availableText': ''},
      ],
      'available': true,
      'saleSoon': false,
      'unavailableText': 'Нет в наличии',
      'careAndConsist': {'consist': '100% хлопок', 'care': 'Ручная стирка'},
      'deliveries': [
        {'name': 'Самовывоз из магазина', 'priceFrom': 0},
      ],
      'availableShops': [
        {
          'shop': {'name': 'МореМолл'},
        },
      ],
      'rating': 5,
    });

    expect(details.name, 'топ кроше из 100% хлопка');
    expect(details.images, ['https://example.test/a2.jpg']);
    expect(details.discount, 31);
    expect(details.canBuy, isTrue);
    expect(details.sizes[1].available, isFalse);
    expect(details.shops, ['МореМолл']);
    expect(details.deliveries.single.price, 0);
    expect(details.rating, 5);
  });

  test('a sold-out or soon item cannot be bought', () {
    final soldOut = readProduct({
      'name': 'платье',
      'available': false,
      'sizes': [
        {'name': 'S', 'available': true},
      ],
    });
    final soon = readProduct({'name': 'платье', 'saleSoon': true});
    final noSize = readProduct({
      'name': 'платье',
      'available': true,
      'sizes': [
        {'name': 'S', 'available': false},
      ],
    });

    expect(soldOut.canBuy, isFalse);
    expect(soon.canBuy, isFalse);
    expect(noSize.canBuy, isFalse);
    expect(readProduct({'name': 'платье'}).canBuy, isTrue);
  });

  test('rails keep the block title and the first linked card', () {
    final rails = readRails([
      {
        'title': 'Весь образ',
        'code': 'OUTFIT_ITEMS',
        'products': [
          {
            'linkedProducts': [
              {
                'id': 1,
                'name': 'джинсы',
                'article': 'ID1',
                'images': {
                  'medium': [
                    {'src': 'https://example.test/j.jpg'},
                  ],
                },
                'url': '/jeans/',
                'price': 4990,
                'oldPrice': 4990,
                'labels': [
                  {'id': 1, 'name': 'НОВИНКА', 'url': ''},
                ],
                'color': {
                  'id': 1,
                  'name': 'синий',
                  'hex': '#0000FF',
                  'sort': 0,
                },
                'videoFirst': false,
                'sizes': [],
                'selected': true,
                'code': 'jeans',
              },
            ],
            'linkedColors': [],
            'moreColors': 0,
          },
        ],
      },
    ]);

    expect(rails.single.title, 'Весь образ');
    expect(rails.single.items.single.name, 'джинсы');
    expect(rails.single.items.single.code, 'jeans');
    expect(rails.single.items.single.price, 4990);
    expect(rails.single.items.single.image, 'https://example.test/j.jpg');
  });

  testWidgets('shows a loader', (tester) async {
    await tester.pumpWidget(_app(() => Completer<ProductPage>().future));
    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('shows an error and retries', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _app(() async {
        calls += 1;
        throw ApiException(AppText.requestFailed);
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppText.requestFailed), findsOneWidget);
    await tester.tap(find.text(AppText.retry.toUpperCase()));
    await tester.pump();
    expect(calls, 2);
  });

  testWidgets('shows the name, price and a disabled sold-out button', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ из лиоцелла',
            'price': 4990,
            'oldPrice': 6990,
            'labels': ['Хит'],
            'available': false,
            'unavailableText': 'Нет в наличии',
          }),
          rails: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ТОП ИЗ ЛИОЦЕЛЛА'), findsOneWidget);
    expect(find.text('4 990 ₽'), findsOneWidget);
    expect(find.text('Нет в наличии'), findsOneWidget);
    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, AppText.addToCart.toUpperCase()),
    );
    expect(button.onPressed, isNull);
  });
}

Widget _app(Future<ProductPage> Function() load) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const ProductScreen(code: 'top'),
      ),
    ],
  );
  return ProviderScope(
    overrides: [productLoaderProvider.overrideWithValue((code) => load())],
    child: MaterialApp.router(theme: ThemeData(), routerConfig: router),
  );
}
