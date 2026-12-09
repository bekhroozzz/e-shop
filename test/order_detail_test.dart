import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/profile/order_detail.dart';
import 'package:idol/features/profile/order_detail_screen.dart';
import 'package:idol/features/profile/orders.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

final _deadline = DateTime.fromMillisecondsSinceEpoch(1796000000000);

Map<String, Object?> _unpaid({bool canCancel = false, bool progress = false}) =>
    {
      if (progress)
        'statusProgress': {
          'currentCheckpointIndex': 1,
          'checkpoints': [
            {'name': 'Оформлен', 'date': '4 дек'},
            {'name': 'Передан в доставку', 'date': '5 дек'},
            {'name': 'Доставлен', 'date': null},
          ],
        },
      'id': 7001000223,
      'accountNumber': 'IDDEV17001000223',
      'online': true,
      'payed': false,
      'paymentCode': 'sber_card',
      'paymentLink': '/api/pay-order/IDDEV17001000223/',
      'timer': 1796000000,
      'canCancel': canCancel,
      'deliveryCode': 'delivery_sf',
      'price': 11000,
      'discountPrice': 1000,
      'deliveryPrice': 0,
      'totalPrice': 12000,
      'deliveryInfo': {
        'name': 'Курьер',
        'withFitting': true,
        'address': 'Москва, Тверская 1',
        'deliveryDate': '2026-12-04',
        'deliveryDayOfWeek': 'пт',
        'deliveryTime': '10:00 – 14:00',
        'routeDescription':
            '<p>Москва, Тверская 1: пройти во двор. выход слева</p>',
        'pickupInfo': {'latitude': '55.7', 'longitude': 37.6},
      },
      'buyerData': {
        'FIRST_NAME': 'Иван',
        'LAST_NAME': null,
        'PHONE': '+7 900 000-00-00',
        'SHIPPING_METHOD_CODE': 'delivery',
        'DELIVERY_ADDRESS_PORCH': '2',
        'DELIVERY_ADDRESS_FLOOR': 5,
      },
      'paymentInfo': {'title': 'Картой', 'error': true},
      'items': [
        {
          'id': 1,
          'name': 'Брюки',
          'status': 'Не собран',
          'price': 5000,
          'basePrice': 6000,
          'quantity': 2,
          'pictureUrl': '',
        },
        {'id': 2, 'name': 'Топ', 'price': 1000, 'quantity': 1},
      ],
    };

Map<String, Object?> _paidGift() => {
  'id': 7001000224,
  'accountNumber': 'IDDEV17001000224',
  'online': true,
  'payed': true,
  'timer': '1796000000000',
  'giftCardData': {'recipientEmail': 'to@idol.ru'},
  'totalPrice': 3000,
  'receipts': [
    {'id': 1, 'title': 'Чек покупки', 'link': 'https://idol.ru/r/1'},
    {'id': 2, 'title': 'Чек возврата', 'link': 'https://idol.ru/r/2'},
    {'id': 3, 'title': 'Чек возврата', 'link': ''},
  ],
  'items': [
    {'id': 3, 'name': 'Сертификат', 'price': 3000, 'quantity': 1},
  ],
};

void main() {
  test('reads two shipments, unpaid first, gift card from the raw first', () {
    final detail = readOrderDetail([_paidGift(), _unpaid()]);

    expect(detail.shipments.map((s) => s.id), [7001000223, 7001000224]);
    expect(detail.giftCard, isTrue);

    final unpaid = detail.shipments.first;
    expect(unpaid.deadline, _deadline);
    expect(detail.shipments.last.deadline, _deadline);
    expect(dashAccountNumber(unpaid.accountNumber!), 'IDDE-V170-0100-0223');
    expect(unpaid.items.first.faded, isTrue);
    expect(unpaid.items.first.pictureUrl, isNull);
    expect(unpaid.items.first.showBasePrice, isTrue);
    expect(unpaid.items.last.faded, isFalse);
    expect(deliveryHeading(unpaid), 'Курьер с примеркой');
    expect(addressLine(unpaid), 'Москва, Тверская 1, 2 подъезд, 5 этаж');
    expect(
      deliveryWhen(unpaid),
      'Доставим: 04 декабря 2026, пт., 10:00 – 14:00',
    );
    expect(unpaid.mapLink, 'https://2gis.ru/geo/37.6,55.7');
    expect(unpaid.lastName, isNull);
    expect(unpaid.paymentError, isTrue);

    final totals = totalsOf(detail.shipments);
    expect(totals.total, 15000);
    expect(totals.price, 11000);
    expect(totals.discount, 1000);
    expect(totals.quantity, 4);

    final receipts = detail.shipments.last.receipts;
    expect(receipts.first.title, 'Чек покупки');
    expect(receipts.map((r) => r.link), [
      'https://idol.ru/r/1',
      'https://idol.ru/r/2',
      null,
    ]);
    expect(receipts[1].title, AppText.returnReceipt);
  });

  test('a gift card is read from the first raw row only', () {
    expect(readOrderDetail([_unpaid(), _paidGift()]).giftCard, isFalse);
  });

  test('delivery line is hidden for omni and keeps a date it cannot parse', () {
    const omni = Shipment(deliveryDate: '2026-12-04', shippingMethod: 'omni');
    const raw = Shipment(deliveryDate: 'завтра');
    expect(deliveryWhen(omni), isNull);
    expect(deliveryWhen(raw), 'Доставим: завтра');
    expect(deliveryHeading(const Shipment()), AppText.orderStore);
    expect(
      deliveryWhen(const Shipment(deliveryDate: '2026-12-04 10:00:00')),
      'Доставим: 04 декабря 2026',
    );
  });

  test('route hint drops the address and fixes capitals', () {
    expect(
      routeHint('<p>Москва, Тверская 1: пройти во двор. выход слева</p>'),
      'Пройти во двор. Выход слева',
    );
    expect(
      routeHint('Выйти из метро. дальше прямо. поверните &amp; идите'),
      'Дальше прямо. Поверните & идите',
    );
  });

  test('the lookup id follows the site and product links open the app', () {
    expect(orderLookupId('IDDEV1', '7001'), '7001');
    expect(orderLookupId('IDDEV1', ''), 'IDDEV1');
    expect(orderLookupId('IDDEV1', 'abc'), 'IDDEV1');
    expect(orderLookupId('IDDEV1', null), 'IDDEV1');
    expect(productRoute('https://idol.ru/product/a-1/?x=1'), '/product/a-1');
    expect(productRoute('https://idol.ru/catalog/'), isNull);
  });

  test('the payment payload is a string and banks come from members', () {
    expect(readPayload('https://qr.nspk.ru/x'), 'https://qr.nspk.ru/x');
    expect(
      () => readPayload(const {'payload': 'x'}),
      throwsA(isA<ApiException>()),
    );
    expect(() => readPayload(''), throwsA(isA<ApiException>()));
    final banks = readBanks(const {
      'members': [
        {'name': 'Сбер', 'logo': 'https://l/s.png', 'url': 'sberpay://x'},
        {'name': 'Без ссылки'},
      ],
    });
    expect(banks.single.name, 'Сбер');
    expect(banks.single.url, 'sberpay://x');
    expect(readBanks(null), isEmpty);
  });

  test('a body that is not a list, or is empty, fails', () {
    expect(() => readOrderDetail(const {'a': 1}), throwsA(isA<ApiException>()));
    expect(() => readOrderDetail(const []), throwsA(isA<ApiException>()));
  });

  testWidgets('an unpaid shipment shows the waiting line and the pay button', (
    tester,
  ) async {
    final paid = <int>[];
    await _pump(
      tester,
      _deadline.subtract(const Duration(minutes: 5)),
      onPay: (s) => paid.add(s.id),
    );

    expect(find.text('ОПЛАТИТЬ 12 000 ₽'), findsOneWidget);
    expect(
      find.textContaining(AppText.waitingPay.toUpperCase(), findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('05:00', findRichText: true), findsOneWidget);
    expect(find.text('ЗАКАЗ №IDDE-V170-0100-0223'), findsOneWidget);
    expect(find.text('ОТМЕНИТЬ ЗАКАЗ'), findsNothing);
    expect(find.text('КАК ДОБРАТЬСЯ'), findsOneWidget);

    await tester.tap(find.text('ОПЛАТИТЬ 12 000 ₽'));
    expect(paid, [7001000223]);
  });

  testWidgets('after the deadline the pay button and waiting line go', (
    tester,
  ) async {
    await _pump(tester, _deadline.add(const Duration(seconds: 1)));

    expect(find.text('ОПЛАТИТЬ 12 000 ₽'), findsNothing);
    expect(
      find.textContaining(AppText.waitingPay.toUpperCase(), findRichText: true),
      findsNothing,
    );
  });

  testWidgets('the status bar lays out three checkpoints', (tester) async {
    await _pump(tester, _deadline, progress: true);

    expect(tester.takeException(), isNull);
    for (final name in ['ОФОРМЛЕН', 'ПЕРЕДАН В ДОСТАВКУ', 'ДОСТАВЛЕН']) {
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('a long item name wraps and a gift card is a row', (
    tester,
  ) async {
    final long = _unpaid()
      ..['items'] = [
        {'id': 1, 'name': 'Очень длинное название ' * 12, 'price': 1},
      ];
    await _pump(tester, _deadline, order: long);
    expect(tester.takeException(), isNull);

    await _pump(tester, _deadline, order: _paidGift());
    expect(tester.takeException(), isNull);
    expect(find.text('СЕРТИФИКАТ'), findsOneWidget);
  });

  testWidgets('a cancellable shipment offers the cancel button', (
    tester,
  ) async {
    final cancelled = <int>[];
    await _pump(
      tester,
      _deadline,
      canCancel: true,
      onCancel: (s) => cancelled.add(s.id),
    );

    await tester.tap(find.text('ОТМЕНИТЬ ЗАКАЗ'));
    expect(cancelled, [7001000223]);
  });
}

Future<void> _pump(
  WidgetTester tester,
  DateTime now, {
  bool canCancel = false,
  bool progress = false,
  Map<String, Object?>? order,
  ValueChanged<Shipment>? onPay,
  ValueChanged<Shipment>? onCancel,
}) {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: OrderDetailView(
          detail: readOrderDetail([
            order ?? _unpaid(canCancel: canCancel, progress: progress),
          ]),
          now: now,
          onRefresh: () async {},
          onPay: onPay ?? (_) {},
          onLink: (_) {},
          onCancel: onCancel ?? (_) {},
          onRepeat: (_) {},
          onProlong: (_) {},
          onProduct: (_) {},
          onMap: (_) {},
        ),
      ),
    ),
  );
}
