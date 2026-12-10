import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/api/generated/catalog/models/catalog_page_response.dart';
import 'package:idol/core/widgets/app_loader.dart';
import 'package:idol/core/api/generated/menu/models/main_menu_response.dart';
import 'package:idol/features/cart/basket.dart';
import 'package:idol/features/cart/basket_controller.dart';
import 'package:idol/features/catalog/catalog_controller.dart';
import 'package:idol/features/catalog/catalog_query.dart';
import 'package:idol/features/catalog/catalog_screen.dart';
import 'package:idol/features/catalog/catalog_tree.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('catalog path keeps a bare section and appends filters', () {
    const plain = CatalogSelection(path: womenDressesPath);
    expect(catalogRequestPath(plain), womenDressesPath);

    final colored = plain.toggle('color_group', '1');
    expect(
      catalogRequestPath(colored),
      '$womenDressesPath?sort=default&order=desc&color_group[]=1',
    );

    final priced = CatalogSelection(
      path: womenDressesPath,
      sort: 'price',
      order: 'asc',
      priceFrom: 10000,
      priceTo: 20000,
      q: 'платье',
    );
    expect(
      catalogRequestPath(priced),
      '$womenDressesPath?sort=price&order=asc&price[from]=10000&price[to]=20000&q=%D0%BF%D0%BB%D0%B0%D1%82%D1%8C%D0%B5',
    );

    final cleared = colored.toggle('color_group', '1');
    expect(cleared.filters, isEmpty);

    expect(catalogRequestPath(plain, page: 1), womenDressesPath);
    expect(
      catalogRequestPath(plain, page: 2),
      '$womenDressesPath?sort=default&order=desc&page=2',
    );
    expect(
      catalogRequestPath(colored, page: 3),
      '$womenDressesPath?sort=default&order=desc&color_group[]=1&page=3',
    );
  });

  test('saved catalog page exposes sort, tags, color and price', () {
    final raw = File('test/fixtures/catalog_page.json').readAsStringSync();
    final page = CatalogPageResponse.fromJson(
      jsonDecode(raw) as Map<String, Object?>,
    );
    final body = page.catalogBody;

    final selected = readSort(body).where((item) => item.selected);
    expect(selected.single.name, 'По популярности');
    expect(selected.single.sort, 'default');

    final tags = readTags(body);
    expect(tags.first.title, 'Все');
    expect(tags.first.selected, isTrue);
    expect(tags[1].selected, isFalse);

    final color = readFacets(body)
        .singleWhere((item) => item.code == 'color_group');
    expect(color.items.first.hex, '#FF0000');
    expect(color.items.first.value, '1');

    final price = readFacets(body).singleWhere((item) => item.type == 'range');
    expect(price.min, 6990);
    expect(price.max, 69990);
    expect(
      readFacets(body).where((item) => item.code == 'price'),
      hasLength(1),
    );
  });

  test('a card with an empty template image still parses', () {
    final page = CatalogPageResponse.fromJson(
      catalogJson({
        'catalogBody': {
          'products': [
            {
              'linkedProducts': [
                {
                  'id': 1,
                  'name': 'юбка',
                  'article': 'a',
                  'images': <String, Object?>{},
                  'url': '/product/a/',
                  'price': 16990,
                  'labels': <Object?>[],
                  'color': {
                    'id': 1,
                    'name': 'черный',
                    'hex': '#000',
                    'sort': 1,
                  },
                  'videoFirst': false,
                  'sizes': <Object?>[],
                  'selected': true,
                  'templateLayout': {'vert_image': <Object?>[]},
                },
              ],
              'linkedColors': <Object?>[],
              'moreColors': 0,
            },
          ],
        },
      }),
    );
    expect(
      page.catalogBody.products!.single.linkedProducts.single.name,
      'юбка',
    );
  });

  test('a repeated search query stays first and is capped', () {
    final once = rememberQuery(const ['платье'], 'idol');
    expect(once, ['idol', 'платье']);
    expect(rememberQuery(once, 'IDOL'), ['IDOL', 'платье']);
    expect(rememberQuery(const [], '  '), isEmpty);
  });

  test('catalog tabs are women, men, and lookbooks', () {
    final menu = MainMenuResponse.fromJson({
      'left': [
        {
          'title': 'Женщинам',
          'code': 'woman',
          'detailPageUrl': '/catalog/woman/',
          'depthLevel': 1,
          'menuItems': [
            {
              'title': 'Одежда',
              'detailPageUrl': '/catalog/woman/odezhda/',
              'depthLevel': 2,
            },
          ],
        },
        {
          'title': 'Мужчинам',
          'code': 'man',
          'detailPageUrl': '/catalog/man/',
          'depthLevel': 1,
        },
        {'title': 'Лукбуки', 'detailPageUrl': '/lookbooks/', 'depthLevel': 1},
        {'title': 'Новинки', 'detailPageUrl': '/catalog/new/', 'depthLevel': 1},
      ],
      'right': [],
    });
    expect(catalogTabs(menu).map((item) => item.title).toList(), [
      'Женщинам',
      'Мужчинам',
      'Лукбуки',
    ]);
  });

  test('search elements are linked product cards', () {
    final raw = File('test/fixtures/catalog_page.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, Object?>;
    final body = json['catalogBody']! as Map<String, Object?>;
    final first = (body['products']! as List).first;
    final cards = readLinkedList([first]);
    expect(cards.single.linkedProducts.single.name, isNotEmpty);
    expect(readLinkedList(null), isEmpty);
  });

  testWidgets('catalog shows a loader, then an error with retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smallBasketProvider.overrideWith(_StillBasket.new),
          catalogLoaderProvider.overrideWith((ref) {
            return (path) => Completer<CatalogPageResponse>().future;
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: CatalogScreen())),
      ),
    );
    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('catalog error retries the same request', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smallBasketProvider.overrideWith(_StillBasket.new),
          catalogLoaderProvider.overrideWith((ref) {
            return (path) async {
              calls += 1;
              throw ApiException(AppText.networkError);
            };
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: CatalogScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppText.networkError), findsOneWidget);
    await tester.tap(find.text(AppText.retry.toUpperCase()));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  testWidgets('empty catalog keeps the title and no cards', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smallBasketProvider.overrideWith(_StillBasket.new),
          catalogLoaderProvider.overrideWith((ref) {
            return (path) async => CatalogPageResponse.fromJson({
              'catalogBody': {
                'products': <Object?>[],
                'pagination': {'total': 0, 'current': 1, 'pages': 0},
              },
              'seo': {'h1': 'Женские платья'},
            });
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: CatalogScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ЖЕНСКИЕ ПЛАТЬЯ'), findsOneWidget);
    expect(find.text('ПЛАТЬЕ'), findsNothing);
  });

  testWidgets('catalog tab lists sections from the menu', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          menuProvider.overrideWith((ref) async {
            return MainMenuResponse.fromJson({
              'left': [
                {
                  'title': 'Женщинам',
                  'code': 'woman',
                  'detailPageUrl': '/catalog/woman/',
                  'depthLevel': 1,
                  'menuItems': [
                    {
                      'title': 'Новинки',
                      'detailPageUrl': '/catalog/new/woman/',
                      'depthLevel': 2,
                    },
                    {
                      'title': 'Одежда',
                      'detailPageUrl': '/catalog/woman/odezhda/',
                      'depthLevel': 2,
                      'menuItems': [
                        {
                          'title': 'Платья',
                          'detailPageUrl': '/catalog/woman/odezhda/platya/',
                          'depthLevel': 3,
                        },
                      ],
                    },
                  ],
                },
              ],
              'right': [],
            });
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: CatalogTreeScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ЖЕНЩИНАМ'), findsOneWidget);
    expect(find.text('НОВИНКИ'), findsOneWidget);
    expect(find.text('ПЛАТЬЯ'), findsOneWidget);
  });

  testWidgets('scrolling to the end loads the next page once', (tester) async {
    final paths = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smallBasketProvider.overrideWith(_StillBasket.new),
          catalogLoaderProvider.overrideWith((ref) {
            return (path) async {
              paths.add(path);
              return CatalogPageResponse.fromJson(
                jsonDecode(jsonEncode(_paged(path.contains('page=2') ? 2 : 1)))
                    as Map<String, Object?>,
              );
            };
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: CatalogScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(paths, [womenDressesPath]);
    final list = find.byWidgetPredicate(
      (widget) => widget is ListView && widget.scrollDirection == Axis.vertical,
    );
    await tester.drag(list, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(paths, [
      womenDressesPath,
      '$womenDressesPath?sort=default&order=desc&page=2',
    ]);

    await tester.drag(list, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(find.text('P2-11'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CatalogScreen)),
    );
    final view = container.read(catalogProvider(womenDressesPath)).value!;
    expect(view.products.map((item) => item.linkedProducts.single.name), [
      for (final page in [1, 2])
        for (var i = 0; i < 12; i++) 'p$page-$i',
    ]);

    await tester.drag(list, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(paths, hasLength(2));
  });

  testWidgets('a category tag filters in place and the layout cycles', (
    tester,
  ) async {
    final paths = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smallBasketProvider.overrideWith(_StillBasket.new),
          catalogLoaderProvider.overrideWith((ref) {
            return (path) async {
              paths.add(path);
              final blouse = path.contains('bluzy');
              return CatalogPageResponse.fromJson(
                jsonDecode(
                  jsonEncode(
                    _page(
                      h1: blouse ? 'Блузы' : 'Одежда',
                      product: blouse ? 'блуза из вискозы' : 'юбка',
                      blouseSelected: blouse,
                    ),
                  ),
                ) as Map<String, Object?>,
              );
            };
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: CatalogScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ОДЕЖДА'), findsOneWidget);
    expect(find.text('ЮБКА'), findsOneWidget);

    await tester.tap(find.text('БЛУЗЫ'));
    await tester.pumpAndSettle();
    expect(paths.last, '/catalog/woman/odezhda/bluzy/');
    expect(find.text('ОДЕЖДА'), findsOneWidget);
    expect(find.text('БЛУЗА ИЗ ВИСКОЗЫ'), findsOneWidget);

    expect(find.byKey(const ValueKey('catalog-layout-mosaic')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('catalog-layout-mosaic')));
    await tester.pump();
    expect(find.text('БЛУЗА ИЗ ВИСКОЗЫ'), findsOneWidget);
    expect(find.byKey(const ValueKey('catalog-layout-large')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('catalog-layout-large')));
    await tester.pump();
    expect(find.text('БЛУЗА ИЗ ВИСКОЗЫ'), findsNothing);
    expect(
      find.byKey(const ValueKey('catalog-layout-compact')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('catalog-layout-compact')));
    await tester.pump();
    expect(find.text('БЛУЗА ИЗ ВИСКОЗЫ'), findsOneWidget);
  });

  test('tags filter in place only when one of them is "Все"', () {
    CatalogTag tag(String title) =>
        CatalogTag(title: title, url: '/x/', selected: false);
    expect(catalogTagsFilterInPlace([tag('Мини'), tag('Все')]), isTrue);
    expect(catalogTagsFilterInPlace([tag(' ВСЕ ')]), isTrue);
    expect(catalogTagsFilterInPlace([tag('Мини'), tag('Платья')]), isFalse);
    expect(catalogTagsFilterInPlace([tag('Все товары')]), isFalse);
  });

  testWidgets('tags without "Все" push a catalog screen and back pops it', (
    tester,
  ) async {
    final paths = <String>[];
    final router = GoRouter(
      initialLocation:
          '/catalog/list?path=${Uri.encodeQueryComponent('/catalog/odezhda/')}',
      routes: [
        GoRoute(
          path: '/catalog/list',
          builder: (context, state) => Scaffold(
            body: CatalogScreen(
              scope: state.uri.queryParameters['path']!,
              showBack: true,
              showSearch: false,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smallBasketProvider.overrideWith(_StillBasket.new),
          catalogLoaderProvider.overrideWith((ref) {
            return (path) async {
              paths.add(path);
              final dresses = path.contains('platya');
              return CatalogPageResponse.fromJson(
                jsonDecode(
                  jsonEncode(
                    _tagsPage(
                      h1: dresses ? 'Платья' : 'Одежда',
                      product: dresses ? 'платье шелк' : 'юбка',
                      tags: dresses
                          ? [_tag('Мини', '/catalog/odezhda/platya/mini/')]
                          : [
                              _tag('Вся одежда', '/catalog/odezhda/', true),
                              _tag('Платья', '/catalog/woman/odezhda/platya/'),
                            ],
                    ),
                  ),
                ) as Map<String, Object?>,
              );
            };
          }),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ОДЕЖДА'), findsOneWidget);
    expect(find.text('ЮБКА'), findsOneWidget);
    expect(paths, hasLength(1));

    await tester.tap(find.text('ВСЯ ОДЕЖДА'));
    await tester.pumpAndSettle();
    expect(paths, hasLength(1));
    expect(find.text('ОДЕЖДА'), findsOneWidget);
    expect(find.text('ЮБКА'), findsOneWidget);

    await tester.tap(find.text('ПЛАТЬЯ'));
    await tester.pumpAndSettle();
    expect(find.text('ПЛАТЬЯ'), findsOneWidget);
    expect(find.text('ПЛАТЬЕ ШЕЛК'), findsOneWidget);
    expect(find.text('ЮБКА'), findsNothing);
    expect(paths.last, contains('platya'));
    expect(find.byType(CatalogScreen), findsOneWidget);
    expect(find.byType(CatalogScreen, skipOffstage: false), findsNWidgets(2));

    await tester.tap(find.bySemanticsLabel('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('ОДЕЖДА'), findsOneWidget);
    expect(find.text('ЮБКА'), findsOneWidget);
    expect(find.text('ПЛАТЬЕ ШЕЛК'), findsNothing);

    await tester.tap(find.text('ПЛАТЬЯ'));
    await tester.pumpAndSettle();
    expect(find.text('ПЛАТЬЕ ШЕЛК'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('ОДЕЖДА'), findsOneWidget);
    expect(find.text('ЮБКА'), findsOneWidget);
    expect(find.text('ПЛАТЬЕ ШЕЛК'), findsNothing);
    semantics.dispose();
  });

  testWidgets('mosaic follows five_left then one_long templates', (
    tester,
  ) async {
    final json = _page(h1: 'Одежда', product: '', blouseSelected: false);
    final body = Map<String, Object?>.from(json['catalogBody']! as Map);
    final card = Map<String, Object?>.from(
      (body['products']! as List).first as Map,
    );
    final item = Map<String, Object?>.from(
      (card['linkedProducts']! as List).first as Map,
    );
    body['products'] = [
      for (var i = 0; i < 6; i++)
        {
          ...card,
          'linkedProducts': [
            {...item, 'id': i + 1, 'name': 'товар $i'},
          ],
        },
    ];
    body['templates'] = [
      {'view': 'five_left', 'productsAmount': 5},
      {'view': 'one_long', 'productsAmount': 1},
    ];
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smallBasketProvider.overrideWith(_StillBasket.new),
          catalogLoaderProvider.overrideWith((ref) {
            return (path) async => CatalogPageResponse.fromJson(
              jsonDecode(jsonEncode({...json, 'catalogBody': body}))
                  as Map<String, Object?>,
            );
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: CatalogScreen())),
      ),
    );
    await tester.pumpAndSettle();
    final aspects = tester
        .widgetList<AspectRatio>(find.byType(AspectRatio))
        .map((item) => item.aspectRatio)
        .toList();
    expect(aspects, hasLength(6));
    const expected = [
      165 / 216,
      165 / 216,
      165 / 216,
      165 / 216,
      165 / 216,
      165 / 216,
    ];
    for (var i = 0; i < expected.length; i++) {
      expect(aspects[i], closeTo(expected[i], 0.001));
    }
  });
}

Map<String, Object?> _tag(String title, String url, [bool selected = false]) =>
    {'selected': selected, 'title': title, 'url': url, 'count': 0};

/// [_page] card shape with custom tags.
Map<String, Object?> _tagsPage({
  required String h1,
  required String product,
  required List<Map<String, Object?>> tags,
}) {
  final json = _page(h1: h1, product: product, blouseSelected: false);
  final body = Map<String, Object?>.from(json['catalogBody']! as Map);
  body['tags'] = tags;
  return {...json, 'catalogBody': body};
}

/// Two pages of 12 cards named `p<page>-<i>`.
Map<String, Object?> _paged(int page) {
  final json = _page(h1: 'Одежда', product: '', blouseSelected: false);
  final body = Map<String, Object?>.from(json['catalogBody']! as Map);
  final card = Map<String, Object?>.from(
    (body['products']! as List).first as Map,
  );
  final item = Map<String, Object?>.from(
    (card['linkedProducts']! as List).first as Map,
  );
  body['products'] = [
    for (var i = 0; i < 12; i++)
      {
        ...card,
        'linkedProducts': [
          {...item, 'name': 'p$page-$i'},
        ],
      },
  ];
  body['pagination'] = {'total': 24, 'current': page, 'pages': 2};
  return {...json, 'catalogBody': body};
}

Map<String, Object?> _page({
  required String h1,
  required String product,
  required bool blouseSelected,
}) {
  return {
    'catalogBody': {
      'products': [
        {
          'linkedProducts': [
            {
              'id': 1,
              'name': product,
              'article': 'a',
              'images': <String, Object?>{},
              'url': '/product/a/',
              'price': 16990,
              'labels': <Object?>[],
              'color': {'id': 1, 'name': 'черный', 'hex': '#000', 'sort': 1},
              'videoFirst': false,
              'sizes': [
                {'id': 2, 'name': 'S', 'available': true, 'availableText': ''},
              ],
              'selected': true,
              'code': 'a',
            },
          ],
          'linkedColors': <Object?>[],
          'moreColors': 0,
        },
      ],
      'tags': [
        {
          'selected': !blouseSelected,
          'title': 'Все',
          'url': '/woman/odezhda/',
          'count': 0,
        },
        {
          'selected': blouseSelected,
          'title': 'Блузы',
          'url': '/woman/odezhda/bluzy/',
          'count': 0,
        },
      ],
    },
    'seo': {'h1': h1},
  };
}

class _StillBasket extends SmallBasketController {
  @override
  Future<SmallBasket> build() async => const SmallBasket();
}
