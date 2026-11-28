import 'package:flutter_test/flutter_test.dart';
import 'package:idol/features/cart/wishlist.dart';

void main() {
  test('reads favorite ids and ignores a row without one', () {
    final ids = readFavoriteIds([
      {'productId': 45944, 'date': '2026-11-28T00:00:00Z'},
      {'date': '2026-11-28T00:00:00Z'},
      'nope',
    ]);
    expect(ids, [45944]);
  });

  test('reads one wishlist page and its page count', () {
    const card = {
      'linkedProducts': [
        {
          'id': 45944,
          'name': 'сумка',
          'article': 'ID1',
          'images': {
            'medium': [
              {'src': 'https://example.test/bag.jpg'},
            ],
          },
          'url': '/bag/',
          'price': 12990,
          'labels': [],
          'color': {'id': 1, 'name': 'бежевый', 'hex': '#000', 'sort': 0},
          'videoFirst': false,
          'sizes': [],
          'selected': true,
          'code': 'bag',
        },
      ],
      'linkedColors': [],
      'moreColors': 0,
    };
    final page = {
      'items': [card],
      'pagination': {'pages': 2, 'current': 1},
    };

    final items = readWishlist(page);
    expect(items.single.id, 45944);
    expect(items.single.code, 'bag');
    expect(items.single.price, 12990);
    expect(wishlistPages(page), 2);
    expect(readWishlist({'items': []}), isEmpty);
  });
}
