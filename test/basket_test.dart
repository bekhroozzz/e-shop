import 'package:flutter_test/flutter_test.dart';
import 'package:idol/features/cart/basket.dart';

void main() {
  test('reads the live basket shape', () {
    final basket = readBasket({
      'success': true,
      'basket': {
        'sum': 17980,
        'promoApplied': false,
        'promoError': 'Промокод не действителен',
        'products': [
          {
            'basketId': 1,
            'productId': 42730,
            'price': 8990,
            'basePrice': 8990,
            'quantity': 2,
            'name': 'топ кроше из 100% хлопка',
            'picture': 'https://example.test/a.webp',
            'canBuy': true,
            'additionalInfo': {
              'artnumber': 'ID6261433100',
              'size': 'M',
              'color': 'черный',
              'limit': 10,
            },
          },
        ],
      },
    });

    expect(basket.sum, 17980);
    expect(basket.count, 2);
    expect(basket.promoError, 'Промокод не действителен');
    expect(basket.lines.single.size, 'M');
    expect(basket.lines.single.limit, 10);
    expect(basket.lines.single.canBuy, isTrue);
  });

  test('a line that cannot be bought is separated', () {
    final basket = readBasket({
      'basket': {
        'products': [
          {
            'basketId': 1,
            'productId': 2,
            'price': 100,
            'basePrice': 100,
            'quantity': 1,
            'name': 'нет',
            'picture': '',
            'canBuy': false,
          },
        ],
      },
    });
    expect(basket.available, isEmpty);
    expect(basket.unavailable.single.name, 'нет');
  });
}
