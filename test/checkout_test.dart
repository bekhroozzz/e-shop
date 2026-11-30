import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/checkout/checkout.dart';
import 'package:idol/features/checkout/checkout_controller.dart';
import 'package:idol/features/checkout/checkout_screen.dart';
import 'package:idol/web_pages.dart';

void main() {
  test('reads the live cart shape, including offer maps', () {
    final data = readCheckout(_live);

    expect(data.cityName, 'Москва и область');
    expect(data.items, hasLength(2));
    expect(data.items.first.size, 'XS');
    expect(data.items.first.quantity, 1);
    expect(data.totalPrice, 28482);
    expect(data.totalDiscount, 1498);
    expect(data.loyaltyToAdd, 7123);
    expect(data.user.mailing, isFalse);

    final omni = data.deliveries.first;
    expect(omni.code, 'omni');
    expect(omni.shipments.first.offers, {'43237': 1, '43525': 1});
    expect(splitDelivery(omni), isFalse);

    final pickup = data.deliveries[2];
    expect(pickup.code, 'pickup');
    expect(pickup.term, '1-3 дня');
    expect(blocksCash(pickup), isTrue);
    expect(blocksCash(omni), isFalse);

    final saved = data.payments.first;
    final fresh = data.payments.lastWhere((payment) => payment.cardId == null);
    expect(saved.cardId, '01a0668e-81f0-78be-9da3-d39164539d2d');
    expect(showsSaveCard(saved), isFalse);
    expect(fresh.code, 'sber');
    expect(showsSaveCard(fresh), isTrue);
    expect(
      paymentCaption(data.payments[1], cashBlocked: true),
      AppText.cashAtPickup,
    );
  });

  test('two different offer sets are two parcels', () {
    final delivery = CheckoutDelivery(
      name: 'Пункт выдачи',
      id: 7,
      code: 'pickup',
      price: 599,
      selected: true,
      shipments: const [
        CheckoutShipment(code: 'a', name: 'Отправление №1', offers: {'1': 1}),
        CheckoutShipment(code: 'b', name: 'Отправление №2', offers: {'2': 2}),
      ],
    );
    expect(splitDelivery(delivery), isTrue);
    expect(activeShipments(delivery), hasLength(2));
    expect(shipmentTitle(delivery, delivery.shipments[1], 1), 'Отправление №2');

    final data = _data(deliveries: [delivery]);
    const draft = CheckoutDraft(deliveryCode: 'pickup');
    expect(orderIsSplit(data, draft), isTrue);
    expect(payLabel(data, draft), AppText.placeOrder);
    expect(firstMissing(data, draft), 'a');
    expect(
      firstMissing(
        data,
        const CheckoutDraft(deliveryCode: 'pickup', points: {'a': 'p1'}),
      ),
      'b',
    );
    expect(
      firstMissing(
        data,
        const CheckoutDraft(
          deliveryCode: 'pickup',
          points: {'a': 'p1', 'b': 'p2'},
        ),
      ),
      isNull,
    );
  });

  test('the cart body matches the selection contract', () {
    final body = checkoutRequest(
      promoCode: '',
      deliveryCode: 'pickup',
      shipments: const [
        CheckoutShipment(code: 'pickup_sf', name: '', offers: {}),
      ],
      paymentCode: 'sber',
      cardId: '01a0668e-81f0-78be-9da3-d39164539d2d',
    );

    expect(body, {
      'promotions': {'myCard': 'false', 'promoCode': '', 'loyalty': 'false'},
      'delivery': {
        'deliveryCode': 'pickup',
        'shipments': [
          {'shipmentCode': 'pickup_sf'},
        ],
      },
      'payment': {
        'paymentCode': 'sber',
        'cardId': '01a0668e-81f0-78be-9da3-d39164539d2d',
      },
    });
  });

  test('a remembered point is sent before the cart response exists', () {
    const draft = CheckoutDraft(
      deliveryCode: 'pickup',
      points: {'pickup_sf': 'point-1'},
    );
    expect(outgoingShipments(draft, null).single.code, 'pickup_sf');
    final body = checkoutRequest(
      promoCode: draft.promoCode,
      deliveryCode: draft.deliveryCode,
      shipments: outgoingShipments(draft, null),
      points: draft.points,
    );
    expect((body['delivery']! as Map)['shipments'], [
      {'shipmentCode': 'pickup_sf', 'pickupPointId': 'point-1'},
    ]);
  });

  test('pickup drops cash and keeps the saved point on disk', () async {
    final data = readCheckout(_live);
    final draft = adoptDraft(
      const CheckoutDraft(deliveryCode: 'pickup', paymentCode: 'cash'),
      _asPickup(data),
    );
    expect(draft.paymentCode, isNot('cash'));

    final store = CheckoutStore.memory();
    const point = SavedPoint(
      id: 'point-1',
      shipmentCode: 'pickup_sf',
      deliveryCode: 'pickup',
      title: 'Пункт выдачи «5post»',
      address: 'г. Москва, ул. Петропавловская 100',
    );
    await store.write([point]);
    final read = await store.read();
    expect(read.single.id, 'point-1');
    expect(decodePoints('nope'), isEmpty);
  });

  test('a second pay tap is ignored while the first is running', () {
    final gate = PayLock();
    expect(gate.take(), isTrue);
    expect(gate.take(), isFalse);
    gate.release();
    expect(gate.take(), isTrue);
  });

  test('pickup points are read from grouped lists', () {
    final spots = readPickupSpots([
      {
        'tkName': '5post',
        'services': <String>[],
        'pickupPoints': [
          {
            'id': '42',
            'name': 'ПВЗ',
            'deliveryService': '5post',
            'address': 'ул. Петропавловская 100',
            'workTime': 'Ежедневно: 9:00 – 20:00',
            'additionalInfo': {'metro': 'Петровско-Разумовская'},
          },
        ],
      },
    ]);
    expect(spots.single.title, 'Пункт выдачи «5post»');
    expect(spots.single.metro, 'Петровско-Разумовская');
  });

  testWidgets('preview shows the quantity and the size tooltip', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_filled(quantity: 2, size: 'XS')));

    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('item-pickup_sf-1')));
    await tester.pump();
    expect(find.text('XS'), findsOneWidget);

    await tester.tap(find.byKey(const Key('item-pickup_sf-1')));
    await tester.pump();
    expect(find.text('XS'), findsNothing);
  });

  testWidgets('a new card shows the save switch', (tester) async {
    var saved = false;
    await tester.pumpWidget(
      _app(_filled(cardId: null), onSaveCard: (value) => saved = value),
    );

    expect(find.text(AppText.saveCard), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('save-card')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-card')));
    expect(saved, isTrue);
  });

  testWidgets('a saved card hides the switch', (tester) async {
    await tester.pumpWidget(_app(_filled(cardId: 'card-1')));
    expect(find.text(AppText.saveCard), findsNothing);
  });

  testWidgets('cash stays unavailable for a pickup point', (tester) async {
    var picked = '';
    await tester.pumpWidget(
      _app(_filled(), onPayment: (payment) => picked = payment.code),
    );

    expect(find.text(AppText.cashAtPickup), findsOneWidget);
    await tester.ensureVisible(find.text(AppText.cashAtPickup));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppText.cashAtPickup));
    expect(picked, isEmpty);
  });

  testWidgets('two parcels use the place-order button', (tester) async {
    await tester.pumpWidget(_app(_split()));
    expect(find.text(AppText.placeOrder.toUpperCase()), findsOneWidget);
    expect(find.textContaining('Доставим 2 посылки'), findsOneWidget);
    expect(find.text('ОТПРАВЛЕНИЕ №1'), findsOneWidget);
    expect(find.text('ОТПРАВЛЕНИЕ №2'), findsOneWidget);
  });

  testWidgets('pay without a point shows the error and asks to scroll', (
    tester,
  ) async {
    String? missing;
    await tester.pumpWidget(
      _app(
        _filled(showError: false),
        onMissing: () {
          missing = 'pickup_sf';
          return 'pickup_sf';
        },
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay')));
    await tester.pumpAndSettle();
    expect(missing, 'pickup_sf');
  });

  testWidgets('the error sits under the point button', (tester) async {
    await tester.pumpWidget(_app(_filled(showError: true)));
    expect(find.text(AppText.pickupRequired), findsOneWidget);
    expect(find.text(AppText.choosePoint.toUpperCase()), findsOneWidget);
  });

  testWidgets('a narrow screen with larger text does not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(_filled(), textScale: 1.3));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

Widget _app(
  CheckoutState state, {
  ValueChanged<CheckoutPayment>? onPayment,
  ValueChanged<bool>? onSaveCard,
  String? Function()? onMissing,
  double textScale = 1,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: CheckoutPage(
      state: state,
      onBack: () {},
      onCity: () {},
      onDelivery: (_) {},
      onPayment: onPayment ?? (_) {},
      onSaveCard: onSaveCard ?? (_) {},
      onPromo: (_) {},
      onPoint: (_) {},
      onMissing: onMissing ?? () => null,
    ),
  );
}

CheckoutState _filled({
  int quantity = 1,
  String size = 'XS',
  String? cardId,
  bool showError = false,
}) {
  return CheckoutState(
    data: _data(
      items: [
        CheckoutItem(
          productId: 1,
          name: 'топ',
          picture: '',
          quantity: quantity,
          size: size,
          canBuy: true,
        ),
      ],
      deliveries: [
        const CheckoutDelivery(
          name: 'Пункт выдачи',
          id: 7,
          code: 'pickup',
          price: 0,
          selected: true,
          term: '1-3 дня',
          shipments: [
            CheckoutShipment(
              code: 'pickup_sf',
              name: 'Отправление №1',
              offers: {},
            ),
          ],
        ),
      ],
      payments: [
        CheckoutPayment(
          code: 'sber',
          name: 'Новая карта',
          description: 'МИР, Visa, Master Card',
          selected: cardId == null,
          active: true,
          shortLabel: '-5%',
          cardId: cardId,
        ),
        const CheckoutPayment(
          code: 'cash',
          name: 'При получении',
          description: 'Наличными или банковской картой',
          selected: false,
          active: true,
        ),
      ],
    ),
    draft: CheckoutDraft(
      deliveryCode: 'pickup',
      paymentCode: 'sber',
      cardId: cardId,
    ),
    showPickupError: showError,
  );
}

CheckoutState _split() {
  return CheckoutState(
    data: _data(
      deliveries: [
        const CheckoutDelivery(
          name: 'Пункт выдачи',
          id: 7,
          code: 'pickup',
          price: 599,
          selected: true,
          shipments: [
            CheckoutShipment(
              code: 'a',
              name: 'Отправление №1',
              offers: {'1': 1},
            ),
            CheckoutShipment(
              code: 'b',
              name: 'Отправление №2',
              offers: {'2': 1},
            ),
          ],
        ),
      ],
      items: const [
        CheckoutItem(
          productId: 1,
          name: 'топ',
          picture: '',
          quantity: 1,
          size: 'XS',
          canBuy: true,
        ),
        CheckoutItem(
          productId: 2,
          name: 'платье',
          picture: '',
          quantity: 1,
          size: 'M',
          canBuy: true,
        ),
      ],
    ),
    draft: const CheckoutDraft(deliveryCode: 'pickup'),
  );
}

CheckoutData _data({
  List<CheckoutItem>? items,
  List<CheckoutDelivery>? deliveries,
  List<CheckoutPayment>? payments,
}) {
  return CheckoutData(
    cityName: 'Москва',
    items: items ?? const [],
    unavailable: const [],
    deliveries: deliveries ?? const [],
    payments: payments ?? const [],
    user: const CheckoutUser(
      name: 'Анна',
      email: '',
      phone: '',
      mailing: false,
    ),
    deliveryPrice: 0,
    totalBasePrice: 29980,
    totalPrice: 28482,
    totalDiscount: 1498,
    totalProducts: 2,
    loyaltyToAdd: 7123,
  );
}

CheckoutData _asPickup(CheckoutData data) {
  return CheckoutData(
    cityName: data.cityName,
    items: data.items,
    unavailable: data.unavailable,
    deliveries: [
      for (final delivery in data.deliveries)
        CheckoutDelivery(
          name: delivery.name,
          id: delivery.id,
          code: delivery.code,
          price: delivery.price,
          selected: delivery.code == 'pickup',
          shipments: delivery.shipments,
          term: delivery.term,
          dateFrom: delivery.dateFrom,
          dateTo: delivery.dateTo,
          payAttention: delivery.payAttention,
        ),
    ],
    payments: data.payments,
    user: data.user,
    deliveryPrice: data.deliveryPrice,
    totalBasePrice: data.totalBasePrice,
    totalPrice: data.totalPrice,
    totalDiscount: data.totalDiscount,
    totalProducts: data.totalProducts,
    loyaltyToAdd: data.loyaltyToAdd,
  );
}

const _live = {
  'cityName': 'Москва и область',
  'basket': {
    'products': [
      {
        'productId': 43525,
        'quantity': 1,
        'name': 'топ',
        'picture': '',
        'canBuy': true,
        'additionalInfo': {'size': 'XS'},
      },
      {
        'productId': 43237,
        'quantity': 1,
        'name': 'платье',
        'picture': '',
        'canBuy': true,
        'additionalInfo': {'size': 'M'},
      },
    ],
    'cantBuyProducts': <Object>[],
    'additionalInfo': {'loyaltyToAdd': 7123},
  },
  'userData': {
    'name': '',
    'email': '',
    'phone': '',
    'showMailingCheckbox': false,
  },
  'deliveries': [
    {
      'name': 'Самовывоз из магазина',
      'id': 3,
      'price': 0,
      'code': 'omni',
      'selected': true,
      'shipments': [
        {
          'deliveryCode': 'omni',
          'name': 'Отправление 1',
          'availableOffers': {'43237': 1, '43525': 1},
        },
        {
          'deliveryCode': 'omni2',
          'name': 'Самовывоз из магазина (omni2)',
          'availableOffers': {'43237': 1, '43525': 1},
        },
      ],
    },
    {
      'name': 'Курьером',
      'id': 7,
      'price': 0,
      'code': 'delivery',
      'selected': false,
      'payAttentionText': 'Укажите фамилию и имя как в паспорте. Для получения товара необходимо предоставить паспорт',
      'shipments': [
        {
          'deliveryCode': 'delivery_sf',
          'name': 'Доставка №1',
          'availableOffers': {'43237': 1, '43525': 1},
        },
      ],
    },
    {
      'name': 'Пункт выдачи',
      'id': 7,
      'price': 0,
      'code': 'pickup',
      'term': '1-3 дня',
      'selected': false,
      'shipments': [
        {
          'deliveryCode': 'pickup_sf',
          'name': 'Отправление №1',
          'availableOffers': {'43237': 1, '43525': 1},
        },
      ],
    },
  ],
  'payments': [
    {
      'code': 'sber',
      'name': 'Карта MIR',
      'description': 'МИР, Visa, Master Card',
      'shortLabel': '-5%',
      'additionalInfo': {
        'cardId': '01a0668e-81f0-78be-9da3-d39164539d2d',
        'cardName': '220220******2424',
      },
      'selected': true,
      'active': true,
    },
    {
      'code': 'cash',
      'name': 'При получении',
      'description': 'Наличными или банковской картой',
      'selected': false,
      'active': true,
    },
    {
      'code': 'sber',
      'name': 'Новая карта',
      'description': 'МИР, Visa, Master Card',
      'shortLabel': '-5%',
      'selected': false,
      'active': true,
    },
  ],
  'deliveryPrice': 0,
  'totalBasePrice': 29980,
  'totalPrice': 28482,
  'totalDiscount': 1498,
  'totalProducts': 2,
};
