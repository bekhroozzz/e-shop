import 'package:flutter_test/flutter_test.dart';
import 'package:idol/features/cart/basket.dart';
import 'package:idol/features/cart/basket_controller.dart';

void main() {
  test('the add tip names a new line and one already there', () {
    expect(cartAddedLabel(false), 'Товар добавлен в корзину');
    expect(cartAddedLabel(true), 'Товар уже в корзине');
  });

  test('reads the small basket used by the navbar', () {
    final basket = readSmallBasket({
      'count': 12,
      'productsIds': [7498, 2076],
    });
    expect(basket.count, 12);
    expect(basket.productIds, [7498, 2076]);
    expect(readSmallBasket(null).count, 0);
    expect(basketHasAny(const [], [1]), isFalse);
    expect(basketHasAny(const [2], [1, null]), isFalse);
    expect(basketHasAny(basket.productIds, [1, 2076]), isTrue);
  });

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
    expect(basket.count, 1);
    expect(basket.lines.single.quantity, 2);
    expect(basket.lines.single.selected, isTrue);
    expect(basket.promoError, 'Промокод не действителен');
    expect(basket.lines.single.size, 'M');
    expect(basket.lines.single.limit, 10);
    expect(basket.lines.single.canBuy, isTrue);
  });

  test('a product link becomes the catalog code', () {
    final basket = readBasket({
      'basket': {
        'products': [
          {
            'basketId': 1,
            'productId': 2,
            'price': 100,
            'name': 'топ',
            'link': '/product/top-kroshe-iz-100-hlopka-id6261433100-50/',
          },
        ],
      },
    });
    expect(
      basket.lines.single.code,
      'top-kroshe-iz-100-hlopka-id6261433100-50',
    );
    expect(productCode(null), isNull);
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

  test('a delayed line is not selected', () {
    final basket = readBasket({
      'basket': {
        'products': [
          {
            'basketId': 1,
            'productId': 2,
            'price': 100,
            'quantity': 1,
            'delay': true,
          },
        ],
      },
    });
    expect(basket.lines.single.selected, isFalse);
  });

  test('edits collapse onto one line and a delete wins', () {
    var pending = <int, BasketEdit>{};
    pending = stageEdit(pending, basketId: 7, quantity: 2);
    pending = stageEdit(pending, basketId: 7, selected: false);
    expect(pending[7]!.quantity, 2);
    expect(pending[7]!.selected, isFalse);

    final view = BasketView(
      lines: [
        BasketLine(
          basketId: 7,
          productId: 1,
          name: 'топ',
          picture: '',
          price: 100,
          basePrice: 100,
          quantity: 1,
          canBuy: true,
          article: '',
          size: '',
          color: '',
          limit: null,
        ),
      ],
      sum: 100,
    );
    final painted = applyEdits(view, pending);
    expect(painted.lines.single.quantity, 2);
    expect(painted.lines.single.selected, isFalse);
    expect(painted.sum, 0);

    pending = stageEdit(pending, basketId: 7, delete: true);
    final gone = applyEdits(view, pending);
    expect(gone.lines, isEmpty);
    expect(gone.sum, 0);
  });

  test('a basket reply without a checkbox keeps the one on screen', () {
    final previous = BasketView(
      lines: [
        BasketLine(
          basketId: 7,
          productId: 1,
          name: 'топ',
          picture: '',
          price: 100,
          basePrice: 100,
          quantity: 1,
          canBuy: true,
          article: '',
          size: '',
          color: '',
          limit: null,
          selected: false,
        ),
      ],
      sum: 0,
    );
    final next = readBasket({
      'basket': {
        'sum': 100,
        'products': [
          {
            'basketId': 7,
            'productId': 1,
            'price': 100,
            'quantity': 1,
            'name': 'топ',
          },
        ],
      },
    });
    expect(next.lines.single.selectionKnown, isFalse);
    expect(adoptSelection(next, previous).lines.single.selected, isFalse);
  });
}
