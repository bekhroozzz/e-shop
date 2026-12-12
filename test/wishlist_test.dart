import 'package:flutter_test/flutter_test.dart';
import 'package:idol/features/cart/wishlist.dart';

void main() {
  test('the favorite id is the selected color, not a size offer', () {
    expect(
      favoriteColorId({
        'colors': [
          {'productId': 42730, 'selected': false},
          {'productId': 42728, 'selected': true},
        ],
      }),
      42728,
    );
    expect(favoriteColorId({'colors': []}), isNull);
    expect(favoriteColorId(null), isNull);
  });

  test('a cart size maps to the wishlist color id', () {
    const wishes = [
      WishItem(
        id: 42728,
        code: 'top',
        name: 'топ',
        sizes: [WishSize(id: 42730, name: 'M', available: true)],
      ),
    ];
    expect(cartFavoriteId(offerId: 42730, code: 'top', wishes: wishes), 42728);
    expect(cartFavoriteId(offerId: 42730, code: 'top'), 42730);
    expect(cartFavoriteId(offerId: 9, code: 'top', wishes: wishes), 42728);
  });

  test('reads favorite ids and ignores a row without one', () {
    final ids = readFavoriteIds([
      {'productId': 45944, 'date': '2026-11-28T00:00:00Z'},
      {'date': '2026-11-28T00:00:00Z'},
      'nope',
    ]);
    expect(ids, [45944]);
  });

  test('reads a live /full page and its page count', () {
    final page = {
      'size': 10,
      'from': 0,
      'total': 5,
      'items': [
        {
          'linkedProducts': [
            {
              'id': 42985,
              'name': 'блуза из 100% вискозы',
              'images': [
                'https://test01.idol.ru/upload/items/27/id/a_01.webp',
                'https://test01.idol.ru/upload/items/27/id/a_02.webp',
              ],
              'url': '/product/bluza/',
              'price': 14990,
              'oldPrice': 14990,
              'labels': [
                {'id': 412, 'name': 'НОВИНКА', 'url': '/catalog/new/'},
              ],
              'selected': true,
              'sizes': [
                {
                  'id': 501,
                  'name': 'S',
                  'available': true,
                  'availableText': 'Последний',
                },
                {'name': ''},
              ],
              'dimensionGrid': {'id': 2, 'grid': []},
              'templateLayout': {
                'vert_image': ['https://test01.idol.ru/upload/items/27/v.webp'],
              },
              'code': 'bluza',
            },
          ],
          'linkedColors': [],
          'moreColors': 0,
        },
        {
          'linkedProducts': [
            {
              'id': 43319,
              'name': 'платье миди из вискозы и льна',
              'images': [],
              'price': 12990,
              'oldPrice': 16990,
              'labels': [
                {'id': 0, 'name': '-24%', 'url': ''},
              ],
              'selected': false,
              'templateLayout': null,
              'code': 'plate-77',
            },
            {
              'id': 43314,
              'name': 'платье миди из вискозы и льна',
              'images': ['https://test01.idol.ru/upload/items/20/p_01.webp'],
              'price': 16990,
              'oldPrice': 16990,
              'labels': [
                {'id': 412, 'name': 'НОВИНКА', 'url': '/catalog/new/'},
              ],
              'selected': true,
              'dimensionGrid': {'id': 2},
              'templateLayout': null,
              'code': 'plate-20',
            },
          ],
          'linkedColors': [],
          'moreColors': 0,
        },
        {
          'linkedProducts': [
            {
              'id': 42032,
              'name': 'очки солнцезащитные',
              'images': ['https://test01.idol.ru/upload/items/50/o_01.webp'],
              'price': 8990,
              'oldPrice': 8990,
              'labels': [],
              'selected': true,
              'dimensionGrid': [],
              'templateLayout': null,
              'code': 'ochki',
            },
          ],
          'linkedColors': [],
          'moreColors': 0,
        },
        {
          'linkedProducts': [
            {
              'id': 3541,
              'name': 'топ из 100% мерсеризованного хлопка',
              'images': ['https://test01.idol.ru/upload/items/231/t_01.webp'],
              'price': 2990,
              'oldPrice': 2990,
              'labels': [],
              'selected': true,
              'templateLayout': {'vert_image': []},
              'code': 'top',
            },
          ],
          'linkedColors': [],
          'moreColors': 0,
        },
      ],
      'pagination': {'total': 5, 'current': 1, 'pages': 1},
    };

    final items = readWishlist(page);
    expect(items, hasLength(4));
    expect(
      items[0].image,
      'https://test01.idol.ru/upload/items/27/id/a_01.webp',
    );
    expect(items[0].photos, [
      'https://test01.idol.ru/upload/items/27/v.webp',
      'https://test01.idol.ru/upload/items/27/id/a_01.webp',
      'https://test01.idol.ru/upload/items/27/id/a_02.webp',
    ]);
    expect(items[0].badges, ['НОВИНКА']);
    expect(items[0].code, 'bluza');
    expect(items[0].sizes.single.id, 501);
    expect(items[0].sizes.single.note, 'Последний');
    expect(items[1].id, 43314);
    expect(items[1].image, 'https://test01.idol.ru/upload/items/20/p_01.webp');
    expect(items[1].price, 16990);
    expect(items[2].badges, isEmpty);
    expect(items[3].id, 3541);
    expect(wishlistPages(page), 1);
    expect(readWishlist({'items': []}), isEmpty);
  });

  test('reads a catalog images object and skips cards without a name', () {
    final items = readWishlist({
      'items': [
        {
          'linkedProducts': [
            {
              'id': 1,
              'name': 'сумка',
              'images': {
                'small': [
                  {'src': 'https://example.test/small.jpg'},
                ],
                'large': [
                  {'src': 'https://example.test/large.jpg'},
                ],
              },
              'price': 100,
            },
          ],
        },
        {
          'linkedProducts': [
            {'id': 2, 'images': []},
          ],
        },
        {'linkedProducts': []},
      ],
    });
    expect(items.single.id, 1);
    expect(items.single.image, 'https://example.test/small.jpg');
    expect(items.single.photos, ['https://example.test/small.jpg']);
  });
}
