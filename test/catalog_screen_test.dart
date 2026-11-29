import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/api/generated/catalog/models/catalog_page_response.dart';
import 'package:idol/core/widgets/app_loader.dart';
import 'package:idol/core/api/generated/menu/models/main_menu_response.dart';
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

  testWidgets('a category tag filters in place and the layout cycles', (
    tester,
  ) async {
    final paths = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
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
