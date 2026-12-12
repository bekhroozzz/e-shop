import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/widgets/app_back_bar.dart';
import 'package:idol/core/widgets/app_image.dart';
import 'package:idol/core/widgets/app_loader.dart';
import 'package:idol/features/cart/basket.dart';
import 'package:idol/features/cart/basket_controller.dart';
import 'package:idol/features/cart/wishlist_controller.dart';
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
    expect(details.shops.single.name, 'МореМолл');
    expect(details.deliveries.single.price, 0);
    expect(details.rating, 5);
    expect(details.colors.single.code, isNull);
  });

  test('gallery follows the website order', () {
    Map<String, String> picture(String name) => {
      'src': 'https://example.test/$name.jpg',
      'srcX2': 'https://example.test/${name}2.jpg',
    };
    final details = readProduct({
      'media': {
        'images': [picture('a'), picture('b'), picture('c')],
        'video': {
          'max': 'https://example.test/v.mp4',
          'video360': 'https://example.test/360.mp4',
        },
      },
      'etchingsImages': [picture('c')],
    });

    expect(
      [for (final slide in details.slides) (slide.url, slide.video)],
      [
        ('https://example.test/a2.jpg', false),
        ('https://example.test/v.mp4', true),
        ('https://example.test/b2.jpg', false),
        ('https://example.test/c2.jpg', false),
        ('https://example.test/360.mp4', true),
      ],
    );
    expect(details.flatImage, 'https://example.test/c2.jpg');
    expect(details.images, [
      'https://example.test/a2.jpg',
      'https://example.test/b2.jpg',
      'https://example.test/c2.jpg',
    ]);
  });

  test('etchings alone are the gallery once', () {
    final details = readProduct({
      'etchingsImages': [
        {'srcX2': 'https://example.test/e2.jpg'},
      ],
    });

    expect(details.slides.single.url, 'https://example.test/e2.jpg');
    expect(details.slides.single.video, isFalse);
    expect(details.images, ['https://example.test/e2.jpg']);
  });

  test('a color url is the other product code', () {
    final details = readProduct({
      'name': 'топ',
      'colors': [
        {
          'name': 'белый',
          'hex': '#ffffff',
          'selected': false,
          'url': '/catalog/white-top/',
        },
      ],
    });

    expect(details.colors.single.code, 'white-top');
  });

  test('reads garment measures and the size chart', () {
    final fit = readFit({
      'sketchImage': 'https://example.test/sketch.jpg',
      'productSizeMeasures': [
        {
          'sizeName': 'S',
          'measures': [
            {'name': 'Длина изделия', 'value': '103,4', 'sketchNumber': 1},
          ],
        },
      ],
      'dimensionGrid': {
        'note': 'рост – 170 см.',
        'grid': [
          {
            'sizeName': 'S',
            'measures': [
              {'name': 'RU', 'value': '44'},
            ],
          },
        ],
      },
    });

    expect(fit.sketch, 'https://example.test/sketch.jpg');
    expect(fit.sizes.single.measures.single.value, '103,4');
    expect(fit.chart.note, 'рост – 170 см.');
    expect(fit.chart.columns, ['S']);
    expect(fit.chart.rows.single.values, ['44']);
  });

  test('reads a delivery date and a free store pickup', () {
    final deliveries = readDeliveries([
      {
        'name': 'Самовывоз из магазина',
        'dateFrom': '2026-11-29T00:00:00+03:00',
        'priceFrom': 0,
        'type': 'omni',
        'icon': 'https://example.test/self.svg',
      },
    ]);

    expect(deliveries.single.store, isTrue);
    expect(deliveries.single.price, 0);
    expect(deliveries.single.date, isNotNull);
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
    expect(soldOut.sizes.single.available, isFalse);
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
                'sizes': [
                  {
                    'id': 9,
                    'name': 'S',
                    'available': true,
                    'availableText': 'Последний',
                  },
                ],
                'selected': true,
                'templateLayout': {'vert_image': 'not-an-image-set'},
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
    expect(rails.single.code, 'OUTFIT_ITEMS');
    expect(rails.single.items.single.name, 'джинсы');
    expect(rails.single.items.single.code, 'jeans');
    expect(rails.single.items.single.price, 4990);
    expect(rails.single.items.single.image, 'https://example.test/j.jpg');
    expect(rails.single.items.single.sizes.single.name, 'S');
    expect(rails.single.items.single.sizes.single.id, 9);
    expect(rails.single.items.single.productId, 1);
  });

  test('the product sheet takes the first style or outfit block', () {
    RailItem item(String code) => RailItem(
      code: code,
      name: code,
      price: 1,
      oldPrice: null,
      image: 'https://example.test/model.jpg',
      flatImage: 'https://example.test/flat.jpg',
      badges: const [],
    );
    final like = ProductRail(
      title: 'Может быть интересно',
      code: 'MAY_LIKE',
      items: [item('c')],
    );
    final outfit = ProductRail(
      title: 'Весь образ',
      code: 'OUTFIT_ITEMS',
      items: [item('a')],
    );
    final style = ProductRail(
      title: 'Идеи стиля',
      code: 'STYLE_IDEAS',
      items: [item('b')],
    );

    expect(addedRail([like, outfit, style])!.code, 'OUTFIT_ITEMS');
    expect(addedRail([like, style])!.title, 'Идеи стиля');
    expect(addedRail([like]), isNull);
    expect(
      readMayLike({
        'title': 'Может быть интересно',
        'code': 'may_like',
        'products': [
          {
            'linkedProducts': [
              {
                'id': 1,
                'name': 'юбка',
                'article': 'ID1',
                'images': {
                  'medium': [
                    {'src': 'https://example.test/model.jpg'},
                  ],
                },
                'etchingsImages': [
                  {'src': 'https://example.test/flat.jpg'},
                ],
                'url': '/skirt/',
                'price': 16990,
                'oldPrice': 18990,
                'labels': <Object>[],
                'color': {'id': 1, 'name': 'черный', 'hex': '#000', 'sort': 0},
                'videoFirst': false,
                'sizes': <Object>[],
                'selected': true,
                'code': 'skirt',
              },
            ],
            'linkedColors': <Object>[],
            'moreColors': 0,
          },
        ],
      })!.title,
      'Может быть интересно',
    );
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

  testWidgets('a server 500 hides its text, keeps back and retry', (
    tester,
  ) async {
    const php = 'Call to a member function createDimensionGrid() on null';
    var calls = 0;
    await tester.pumpWidget(
      _app(() async {
        calls += 1;
        throw readApiError({'code': 0, 'message': php}, statusCode: 500);
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppText.requestFailed), findsOneWidget);
    expect(find.text(php), findsNothing);
    expect(find.byType(AppBackBar), findsOneWidget);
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

  testWidgets('add opens the size sheet and sends the chosen offer', (
    tester,
  ) async {
    final added = <int>[];
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
            'sizes': [
              {
                'id': 11,
                'name': 'S',
                'available': true,
                'availableText': 'Последний',
              },
              {'id': 12, 'name': 'M', 'available': false},
            ],
          }),
          rails: const [],
        ),
        basket: () => _RecordingBasket(added),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(TextButton, AppText.addToCart.toUpperCase()),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppText.chooseSize.toUpperCase()), findsOneWidget);
    expect(find.text(AppText.lastPiece.toUpperCase()), findsOneWidget);
    expect(find.text(AppText.notifyArrival.toUpperCase()), findsOneWidget);
    await tester.tap(find.text('S'));
    await tester.pump();
    await tester.pump();
    expect(find.text(AppText.addedInCart), findsOneWidget);
    await tester.pumpAndSettle();
    expect(added, [11]);
    expect(find.text(AppText.addedToCart.toUpperCase()), findsNothing);
    await tester.tap(
      find.widgetWithText(TextButton, AppText.goCart.toUpperCase()),
    );
    await tester.pumpAndSettle();
    expect(find.text('opened-cart'), findsOneWidget);
  });

  testWidgets('add opens the loaded style or outfit row', (tester) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
            'colors': [
              {'name': 'вишнёвый', 'hex': '#800000', 'selected': true},
            ],
            'sizes': [
              {'id': 11, 'name': 'M', 'available': true},
            ],
          }),
          rails: [
            ProductRail(
              title: 'Идеи стиля',
              code: 'STYLE_IDEAS',
              items: [
                RailItem(
                  code: 'skirt',
                  name: 'юбка',
                  price: 16990,
                  oldPrice: 18990,
                  image: 'https://example.test/model.jpg',
                  flatImage: 'https://example.test/flat.jpg',
                  badges: const [],
                  sizes: const [
                    ProductSize(id: 21, name: 'S', available: true, note: ''),
                  ],
                ),
              ],
            ),
          ],
        ),
        basket: () => _RecordingBasket([]),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(TextButton, AppText.addToCart.toUpperCase()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('M'));
    await tester.pumpAndSettle();

    expect(find.text(AppText.addedToCart.toUpperCase()), findsOneWidget);
    expect(
      find.text('${AppText.colorLabel} вишнёвый'.toUpperCase()),
      findsOneWidget,
    );
    expect(find.text('ИДЕИ СТИЛЯ'), findsOneWidget);
    expect(find.text('ЮБКА'), findsOneWidget);
    expect(find.text('16 990 ₽'), findsOneWidget);
    expect(find.text('18 990 ₽'), findsOneWidget);
    final image = tester.widget<AppImage>(find.byType(AppImage).last);
    expect(image.url, 'https://example.test/flat.jpg');
  });

  testWidgets('adding a size already in the basket says so', (tester) async {
    final added = <int>[];
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
            'sizes': [
              {'id': 11, 'name': 'S', 'available': true},
            ],
          }),
          rails: const [],
        ),
        basket: () => _RecordingBasket(added, ids: const [11]),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(TextButton, AppText.addToCart.toUpperCase()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('S'));
    await tester.pump();
    await tester.pump();
    expect(find.text(AppText.alreadyInCart), findsOneWidget);
    expect(added, [11]);
    await tester.pump(cartTipHold);
  });

  testWidgets('a size already in the basket still offers add', (tester) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
            'sizes': [
              {'id': 11, 'name': 'S', 'available': true},
            ],
          }),
          rails: const [],
        ),
        basket: _StockedBasket.new,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(TextButton, AppText.addToCart.toUpperCase()),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(TextButton, AppText.goCart.toUpperCase()),
      findsNothing,
    );
  });

  testWidgets('header stays clear over the photo, then shows logo and cart', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
          }),
          rails: [
            for (var i = 0; i < 3; i++)
              ProductRail(
                title: 'ряд $i',
                items: [
                  RailItem(
                    code: '$i',
                    name: 'вещь',
                    price: 1,
                    oldPrice: null,
                    image: null,
                    badges: const [],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(AppText.back), findsOneWidget);
    expect(find.byKey(const Key('product-header-logo')), findsNothing);
    expect(find.byKey(const Key('product-header')), findsNothing);

    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(AppText.back), findsOneWidget);
    expect(find.byKey(const Key('product-header-logo')), findsOneWidget);
    expect(
      tester.widget<ColoredBox>(find.byKey(const Key('product-header'))).color,
      const Color(0xFFFFFFFF),
    );
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.bySemanticsLabel(AppText.cart),
              matching: find.byType(SvgPicture),
            ),
          )
          .width,
      lessThan(20),
    );

    await tester.tap(find.bySemanticsLabel(AppText.cart));
    await tester.pumpAndSettle();
    expect(find.text('opened-cart'), findsOneWidget);
  });

  testWidgets('the header bag shows the small-basket count', (tester) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
          }),
          rails: [
            for (var i = 0; i < 3; i++)
              ProductRail(
                title: 'ряд $i',
                items: [
                  RailItem(
                    code: '$i',
                    name: 'вещь',
                    price: 1,
                    oldPrice: null,
                    image: null,
                    badges: const [],
                  ),
                ],
              ),
          ],
        ),
        basket: _CountedBasket.new,
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.bySemanticsLabel(AppText.cart),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('two rails with the same title build without a key clash', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
          }),
          rails: [
            for (var i = 0; i < 2; i++)
              ProductRail(
                title: AppText.wholeLook,
                items: [
                  RailItem(
                    code: '$i',
                    name: 'вещь',
                    price: 1,
                    oldPrice: null,
                    image: null,
                    badges: const [],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(AppText.wholeLook.toUpperCase()), findsWidgets);
  });

  testWidgets('a recommendation plus picks a size, a tap opens the product', (
    tester,
  ) async {
    final added = <int>[];
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
          }),
          rails: [
            ProductRail(
              title: 'Рекомендуем',
              items: [
                RailItem(
                  code: 'jeans',
                  name: 'джинсы',
                  price: 4990,
                  oldPrice: null,
                  image: null,
                  badges: const [],
                  sizes: const [
                    ProductSize(id: 9, name: 'S', available: true, note: ''),
                  ],
                ),
              ],
            ),
          ],
        ),
        basket: () => _RecordingBasket(added),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -2500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('rail-add-jeans')));
    await tester.tap(find.byKey(const Key('rail-add-jeans')));
    await tester.pumpAndSettle();
    expect(find.text(AppText.chooseSize.toUpperCase()), findsOneWidget);
    await tester.tap(find.text('S'));
    await tester.pumpAndSettle();
    expect(added, [9]);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('ДЖИНСЫ'));
    await tester.tap(find.text('ДЖИНСЫ'));
    await tester.pumpAndSettle();
    expect(find.text('product-jeans'), findsOneWidget);
  });

  testWidgets('a recommendation already in the cart shows a check', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
          }),
          rails: [
            ProductRail(
              title: 'Рекомендуем',
              items: [
                RailItem(
                  productId: 3,
                  code: 'jeans',
                  name: 'джинсы',
                  price: 4990,
                  oldPrice: null,
                  image: null,
                  badges: const [],
                  sizes: const [
                    ProductSize(id: 9, name: 'S', available: true, note: ''),
                  ],
                ),
              ],
            ),
          ],
        ),
        basket: _MarkedBasket.new,
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -2500));
    await tester.pumpAndSettle();
    final picture = tester.widget<SvgPicture>(
      find.descendant(
        of: find.byKey(const Key('rail-add-jeans')),
        matching: find.byType(SvgPicture),
      ),
    );
    expect(
      (picture.bytesLoader as SvgAssetLoader).assetName,
      'assets/icons/check.svg',
    );
    await tester.tap(find.byKey(const Key('rail-add-jeans')));
    await tester.pumpAndSettle();
    expect(find.text(AppText.chooseSize.toUpperCase()), findsOneWidget);
  });

  testWidgets('another color opens that product', (tester) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
            'colors': [
              {
                'name': 'черный',
                'hex': '#000000',
                'selected': true,
                'url': '/black/',
              },
              {
                'name': 'белый',
                'hex': '#ffffff',
                'selected': false,
                'url': '/catalog/white-top/',
              },
            ],
          }),
          rails: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('color-white-top')));
    await tester.pumpAndSettle();
    expect(find.text('product-white-top'), findsOneWidget);
  });

  testWidgets('whole look scrolls to its block', (tester) async {
    await tester.pumpWidget(
      _app(
        () async => ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
          }),
          rails: [
            ProductRail(
              title: AppText.wholeLook,
              items: [
                RailItem(
                  code: 'jeans',
                  name: 'джинсы',
                  price: 1,
                  oldPrice: null,
                  image: null,
                  badges: const [],
                ),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final link = find.widgetWithText(
      TextButton,
      AppText.wholeLook.toUpperCase(),
    );
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    final before = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;
    await tester.tap(link);
    await tester.pumpAndSettle();
    final after = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;
    expect(after, greaterThan(before));
  });

  testWidgets('returning to a product reloads it behind the open page', (
    tester,
  ) async {
    final loads = <int>[0];
    final gate = Completer<void>();
    await tester.pumpWidget(
      _app(() async {
        loads[0]++;
        if (loads[0] > 1) await gate.future;
        return ProductPage(
          details: readProduct({
            'name': 'топ',
            'price': 1000,
            'available': true,
          }),
          rails: const [],
        );
      }),
    );
    await tester.pumpAndSettle();
    expect(loads.single, 1);
    expect(find.text('ТОП'), findsOneWidget);

    final navigator = Navigator.of(tester.element(find.byType(ProductScreen)));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const Text('away')));
    await tester.pumpAndSettle();
    expect(find.text('away'), findsOneWidget);

    navigator.pop();
    await tester.pumpAndSettle();

    expect(loads.single, 2);
    expect(find.text('ТОП'), findsOneWidget);
    expect(find.byType(AppLoader), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('ТОП'), findsOneWidget);
  });
}

Widget _app(
  Future<ProductPage> Function() load, {
  SmallBasketController Function()? basket,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const ProductScreen(code: 'top'),
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const Text('opened-cart'),
      ),
      GoRoute(
        path: '/product/:code',
        builder: (context, state) =>
            Text('product-${state.pathParameters['code']}'),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      productLoaderProvider.overrideWithValue((code) => load()),
      smallBasketProvider.overrideWith(basket ?? _EmptyBasket.new),
      favoriteIdsProvider.overrideWith(_EmptyFavorites.new),
    ],
    child: MaterialApp.router(theme: ThemeData(), routerConfig: router),
  );
}

class _EmptyBasket extends SmallBasketController {
  @override
  Future<SmallBasket> build() async => const SmallBasket();
}

class _EmptyFavorites extends FavoriteController {
  @override
  Future<List<int>> build() async => const [];
}

class _MarkedBasket extends SmallBasketController {
  @override
  Future<SmallBasket> build() async =>
      const SmallBasket(count: 1, productIds: [3]);
}

class _StockedBasket extends SmallBasketController {
  @override
  Future<SmallBasket> build() async =>
      const SmallBasket(count: 1, productIds: [11]);
}

class _CountedBasket extends SmallBasketController {
  @override
  Future<SmallBasket> build() async =>
      const SmallBasket(count: 4, productIds: [1, 2, 3, 4]);
}

class _RecordingBasket extends SmallBasketController {
  _RecordingBasket(this.added, {this.ids = const []});

  final List<int> added;
  final List<int> ids;

  @override
  Future<SmallBasket> build() async =>
      SmallBasket(count: ids.length, productIds: ids);

  @override
  Future<void> add(int productId) async {
    added.add(productId);
    ref
        .read(cartHintProvider.notifier)
        .show(cartAddedLabel(ids.contains(productId)));
  }
}
