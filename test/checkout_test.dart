import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/cart/basket.dart';
import 'package:idol/features/cart/basket_controller.dart';
import 'package:idol/features/checkout/checkout.dart';
import 'package:idol/features/checkout/checkout_controller.dart';
import 'package:idol/features/checkout/checkout_screen.dart';
import 'package:idol/features/checkout/courier.dart';
import 'package:idol/features/checkout/pickup_map_screen.dart';
import 'package:idol/features/checkout/pickup_points.dart';
import 'package:idol/web_pages.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';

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

  testWidgets('empty deliveries keeps the goods and the city', (tester) async {
    await tester.pumpWidget(
      _app(
        CheckoutState(
          draft: const CheckoutDraft(),
          data: _data(
            items: const [
              CheckoutItem(
                productId: 1,
                name: 'топ',
                picture: '',
                quantity: 1,
                size: 'XS',
                canBuy: true,
              ),
            ],
            payments: const [
              CheckoutPayment(
                code: 'sber',
                name: 'Новая карта',
                description: '',
                selected: true,
                active: true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text(AppText.noDelivery), findsOneWidget);
    expect(find.text(AppText.yourItems.toUpperCase()), findsOneWidget);
    expect(find.byKey(const Key('item-order-1')), findsOneWidget);
    expect(find.text('Москва'), findsOneWidget);
    expect(find.text(AppText.recipient.toUpperCase()), findsNothing);
    expect(find.text(AppText.paymentMethods.toUpperCase()), findsNothing);
    expect(find.text(AppText.yourOrder.toUpperCase()), findsNothing);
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

  testWidgets('pay without a recipient does not create an order', (
    tester,
  ) async {
    var placed = false;
    await tester.pumpWidget(
      _app(
        _filled(),
        onPlace: (_) async {
          placed = true;
        },
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay')));
    await tester.pumpAndSettle();
    expect(placed, isFalse);
    expect(find.text(AppText.recipientMissing), findsOneWidget);
  });

  test('the order body matches the checkout submit', () {
    final data = CheckoutData(
      cityName: 'Санкт-Петербург',
      items: const [],
      unavailable: const [],
      deliveries: const [
        CheckoutDelivery(
          name: 'Самовывоз из магазина',
          id: 3,
          code: 'omni',
          price: 0,
          selected: true,
          shipments: [CheckoutShipment(code: 'omni', name: '', offers: {})],
        ),
      ],
      payments: const [
        CheckoutPayment(
          id: 14,
          code: 'sber',
          name: 'Новая карта',
          description: 'МИР, Visa, Master Card',
          selected: true,
          active: true,
          shortLabel: '-5%',
        ),
      ],
      user: const CheckoutUser(
        name: 'Бехруз Абдивохидов',
        email: 'kenzo.su@bk.ru',
        phone: '+79324726364',
        mailing: true,
      ),
      deliveryPrice: 0,
      totalBasePrice: 10990,
      totalPrice: 10441,
      totalDiscount: 549,
      totalProducts: 1,
      loyaltyToAdd: 0,
    );
    final body = orderBody(
      data: data,
      draft: const CheckoutDraft(
        deliveryCode: 'omni',
        paymentCode: 'sber',
        points: {'omni': '000004081'},
        saveCard: true,
      ),
      name: 'Бехруз Абдивохидов',
      email: 'kenzo.su@bk.ru',
      phone: '+7 932 472-63-64',
      mailing: true,
      timezone: '+5',
    );

    expect(body, {
      'delivery': {
        'id': 3,
        'code': 'omni',
        'price': 0,
        'comment': '',
        'shipments': [
          {'deliveryCode': 'omni', 'pickupPointId': '000004081'},
        ],
      },
      'promocode': '',
      'callForConfirm': false,
      'customer': {
        'fio': 'Бехруз Абдивохидов',
        'email': 'kenzo.su@bk.ru',
        'phone': '+79324726364',
      },
      'payment': {
        'id': 14,
        'code': 'sber',
        'name': 'Новая карта',
        'description': 'МИР, Visa, Master Card',
        'shortLabel': '-5%',
        'additionalInfo': null,
        'image': null,
        'selected': true,
        'active': true,
        'inactiveReason': null,
      },
      'useMyCard': false,
      'useLoyalty': false,
      'clientTimezone': '+5',
      'saveCard': true,
      'mailing': true,
    });
  });

  test('two created shipments keep both ids', () {
    final orders = readPlacedOrders(const [
      {
        'url': '/api/pay-order/IDDEV17001000220/',
        'order': {
          'id': 7001000220,
          'payed': false,
          'buyerData': {
            'shop': {'name': 'Европолис'},
          },
        },
      },
      {
        'url': '/api/pay-order/IDDEV17001000221/',
        'order': {'id': 7001000221, 'payed': true},
      },
    ]);

    expect(orders, hasLength(2));
    expect(orders.first.id, '7001000220');
    expect(orders.first.url, '/api/pay-order/IDDEV17001000220/');
    expect(orders.first.payed, isFalse);
    expect(orders.last.payed, isTrue);
  });

  test('the point button follows the delivery', () {
    expect(pointButtonLabel('omni', chosen: false), AppText.chooseStore);
    expect(pointButtonLabel('omni', chosen: true), AppText.otherStore);
    expect(pointButtonLabel('pickup', chosen: false), AppText.choosePoint);
    expect(pointButtonLabel('pickup', chosen: true), AppText.otherPoint);
  });

  testWidgets('the point button spins while the cart reloads', (tester) async {
    await tester.pumpWidget(_app(_filled(refreshing: true)));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
    expect(find.text(AppText.choosePoint.toUpperCase()), findsNothing);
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

  test('a store with more stock is listed first', () {
    const items = [PickupStockItem('43525', ''), PickupStockItem('9', '')];
    final groups = readPickupGroups(
      _stores,
      items: items,
      store: true,
      shipmentCode: 'omni',
    );
    final places = byStock(
      visiblePlaces(groups, fittingOnly: false, brands: const {}),
    );
    expect(places.first.name, 'Афимолл');
    expect(places.first.availability, 'Доступно 1 товар из 2');
    expect(places.last.shipmentCode, 'omni2');
    final laterOnly = readPickupGroups(
      [
        {
          'tkName': 'omni',
          'pickupPoints': [
            {
              'id': '1',
              'name': 'Позже',
              'availableOffers': {
                'omni': <String, int>{},
                'omni2': {'43525': 1},
              },
            },
          ],
        },
      ],
      store: true,
      shipmentCode: 'omni',
    );
    expect(laterOnly.single.places.single.shipmentCode, 'omni2');
    expect(places.last.products.last.available, isFalse);
    expect(searchPlaces(places, 'салар').single.name, 'Саларис');
  });

  test('fitting keeps carriers that allow it, including points without their own services', () {
    final groups = readPickupGroups([
      {
        'tkName': 'CDEK',
        'services': ['fitting'],
        'pickupPoints': [
          {'id': 'a', 'name': 'Постамат', 'latitude': 1, 'longitude': 2},
        ],
      },
      {
        'tkName': 'BOX',
        'services': ['partialDelivery'],
        'pickupPoints': [
          {'id': 'b', 'name': 'Склад', 'latitude': 1, 'longitude': 2},
        ],
      },
    ], shipmentCode: 'pickup_sf');
    final fitted = visiblePlaces(groups, fittingOnly: true, brands: const {});
    expect(fitted.single.id, 'a');
    expect(fitted.single.shipmentCode, 'pickup_sf');
    expect(kmLabel(6.8), '6,8 км');
    expect(kmLabel(0), isNull);
    final piled = readPickupGroups([
      {
        'tkName': 'CDEK',
        'services': <String>[],
        'pickupPoints': [
          {'id': 'a', 'name': 'A', 'latitude': 55.75, 'longitude': 37.62},
          {'id': 'b', 'name': 'B', 'latitude': 55.75, 'longitude': 37.62},
          {'id': 'c', 'name': 'C', 'latitude': 55.76, 'longitude': 37.64},
        ],
      },
    ]);
    final spots = piled.single.places;
    expect(sameSpot(spots.take(2).toList()), isTrue);
    expect(sameSpot(spots), isFalse);
    expect(markerAsset('cdek'), 'assets/icons/map/marker-cdek.png');
    expect(markerAsset('omni'), 'assets/icons/map/marker.png');
  });

  test('a store that only has later stock is sent as omni2', () {
    final data = readCheckout(_live);
    const draft = CheckoutDraft(
      deliveryCode: 'omni',
      points: {'omni2': '000004063'},
      warehouses: {'omni2': 'ID0000002'},
    );
    final body = checkoutRequest(
      promoCode: '',
      deliveryCode: draft.deliveryCode,
      shipments: outgoingShipments(draft, data),
      points: draft.points,
      warehouses: draft.warehouses,
    );
    expect((body['delivery']! as Map)['shipments'], [
      {
        'shipmentCode': 'omni2',
        'pickupPointId': '000004063',
        'dispatchWarehouse': 'ID0000002',
      },
    ]);
    const ready = CheckoutDraft(
      deliveryCode: 'omni',
      points: {'omni': '000004077'},
      warehouses: {'omni': 'ID0000002'},
    );
    expect(
      (checkoutRequest(
            promoCode: '',
            deliveryCode: ready.deliveryCode,
            shipments: outgoingShipments(ready, data),
            points: ready.points,
            warehouses: ready.warehouses,
          )['delivery']!
          as Map)['shipments'],
      [
        {
          'shipmentCode': 'omni',
          'pickupPointId': '000004077',
          'dispatchWarehouse': 'ID0000002',
        },
      ],
    );
    const mixed = CheckoutDelivery(
      name: 'Самовывоз',
      id: 3,
      code: 'omni',
      price: 0,
      selected: true,
      shipments: [
        CheckoutShipment(code: 'omni', name: '', offers: {'1': 1}),
        CheckoutShipment(code: 'omni2', name: '', offers: {'2': 1}),
      ],
    );
    expect(splitDelivery(mixed), isFalse);
    expect(activeShipments(mixed).single.code, 'omni');
    expect(
      firstMissing(data, const CheckoutDraft(deliveryCode: 'omni')),
      'omni',
    );
    expect(firstMissing(data, draft), isNull);
  });

  test('a new store replaces the previous one even as omni2', () {
    const atrium = SavedPoint(
      id: '000004077',
      shipmentCode: 'omni',
      deliveryCode: 'omni',
      title: 'Атриум',
      address: 'Земляной Вал',
    );
    const salaris = SavedPoint(
      id: '000004069',
      shipmentCode: 'omni2',
      deliveryCode: 'omni',
      title: 'Саларис',
      address: 'Киевское шоссе',
    );
    final saved = rememberPoint([atrium], salaris, shareStore: true);
    final points = rememberChoice(
      const {'omni': '000004077'},
      salaris,
      salaris.id,
      shareStore: true,
    );
    expect(saved.single.title, 'Саларис');
    expect(points, {'omni2': '000004069'});
    final shown = selectedPoint(
      saved,
      CheckoutDraft(deliveryCode: 'omni', points: points),
      'omni',
      'omni',
      shareStore: true,
    );
    expect(shown?.id, '000004069');

    const firstParcel = SavedPoint(
      id: 'a',
      shipmentCode: 'pickup_sf',
      deliveryCode: 'pickup',
      title: 'Первый',
      address: '',
    );
    const secondParcel = SavedPoint(
      id: 'b',
      shipmentCode: 'pickup_sfs',
      deliveryCode: 'pickup',
      title: 'Второй',
      address: '',
    );
    expect(
      rememberPoint([firstParcel], secondParcel, shareStore: false),
      hasLength(2),
    );
  });

  test('requested omni stays when the cart still marks pickup', () {
    final data = readCheckout(_live);
    final asked = adoptDraft(
      const CheckoutDraft(deliveryCode: 'omni'),
      _asPickup(data),
    );
    expect(asked.deliveryCode, 'omni');
  });

  test('the cart sends the chosen point and the other shipment', () {
    const delivery = CheckoutDelivery(
      name: 'Пункт выдачи',
      id: 7,
      code: 'pickup',
      price: 300,
      selected: false,
      shipments: [
        CheckoutShipment(code: 'pickup_sf', name: '', offers: {'1': 1}),
        CheckoutShipment(code: 'pickup_sfs', name: '', offers: {'1': 1}),
      ],
    );
    final data = _data(deliveries: const [delivery]);
    const draft = CheckoutDraft(
      deliveryCode: 'pickup',
      paymentCode: 'sber_sbp',
      points: {'pickup_sf': 'cdek-SPB61'},
      warehouses: {'pickup_sf': 'ID0000002'},
    );
    expect(
      checkoutRequest(
        promoCode: '',
        deliveryCode: draft.deliveryCode,
        shipments: outgoingShipments(draft, data),
        points: draft.points,
        warehouses: draft.warehouses,
        paymentCode: draft.paymentCode,
      ),
      {
        'promotions': {'myCard': 'false', 'promoCode': '', 'loyalty': 'false'},
        'delivery': {
          'deliveryCode': 'pickup',
          'shipments': [
            {
              'dispatchWarehouse': 'ID0000002',
              'shipmentCode': 'pickup_sf',
              'pickupPointId': 'cdek-SPB61',
            },
            {'shipmentCode': 'pickup_sfs'},
          ],
        },
        'payment': {'paymentCode': 'sber_sbp'},
      },
    );
  });

  test('pickup detail is the checkout card and the warehouse', () {
    final detail = readPickupDetail({
      'name': 'Постамат «5POST»',
      'id': '5post-649cd971-65ab-497e-a29b-4cb48ea25bfd',
      'address': 'Солнечная ул, 42',
      'metro': '',
      'workTime': 'Ежедневно: с 08:00 до 22:00',
      'deliveryDateMin': '2026-12-06',
      'deliveryDateMax': '2026-12-06',
      'payAttentionText':
          'Для получения товара необходимо предоставить паспорт',
      'additionalInfo': {
        'dispatchWarehouse': 'ID0000002',
        'deliveryRules': 'без примерки примерки и частичного выкупа 14 500 ₽',
        'payments': 'на сайте, при получении наличными или банковской картой',
        'storeDays': '7 дней',
      },
    });
    expect(detail?.warehouse, 'ID0000002');
    expect(detail?.metro, isNull);
    const picked = SavedPoint(
      id: '5post-649cd971-65ab-497e-a29b-4cb48ea25bfd',
      shipmentCode: 'pickup_sf',
      deliveryCode: 'pickup',
      title: '5POST',
      address: '',
      note: 'Доступны все товары',
    );
    final shown = pointWithDetail(picked, detail!);
    expect(shown.title, 'Постамат «5POST»');
    expect(shown.address, 'Солнечная ул, 42');
    expect(shown.hours, 'Ежедневно: с 08:00 до 22:00');
    expect(shown.note, 'Доступны все товары');
    expect(
      shown.deliveryLine,
      'Доставка: 06 декабря, вс, срок хранения: 7 дней',
    );
    expect(shown.rules, 'без примерки примерки и частичного выкупа 14 500 ₽');
    expect(
      shown.payments,
      'на сайте, при получении наличными или банковской картой',
    );
    expect(shown.attention, contains('паспорт'));
    expect(shown.dispatchWarehouse, 'ID0000002');
    expect(
      pickupDeliveryLine('2026-12-06', '2026-12-08', null),
      'Доставка: 06 декабря, вс – 08 декабря, вт',
    );

    final place = readPickupGroups([
      {
        'tkName': 'CDEK',
        'services': ['fitting'],
        'pickupPoints': [
          {
            'id': 'cdek-SPB61',
            'name': 'CDEK',
            'additionalInfo': {'dispatchWarehouse': 'ID0000002'},
          },
        ],
      },
    ], shipmentCode: 'pickup_sf').single.places.single;
    expect(place.warehouse, 'ID0000002');
    expect(place.fitting, isTrue);
    expect(place.shipmentCode, 'pickup_sf');
  });

  testWidgets('a chosen pickup shows the detail lines', (tester) async {
    const point = SavedPoint(
      id: '5post',
      shipmentCode: 'pickup_sf',
      deliveryCode: 'pickup',
      title: 'Постамат «5POST»',
      address: 'Солнечная ул, 42',
      hours: 'Ежедневно: с 08:00 до 22:00',
      deliveryLine: 'Доставка: 06 декабря, вс, срок хранения: 7 дней',
      rules: 'без примерки примерки и частичного выкупа 14 500 ₽',
      payments: 'на сайте, при получении наличными или банковской картой',
    );
    final filled = _filled();
    await tester.pumpWidget(
      _app(
        CheckoutState(
          data: filled.data,
          draft: filled.draft.copy(points: const {'pickup_sf': '5post'}),
          saved: const [point],
        ),
      ),
    );

    expect(find.text('ПОСТАМАТ «5POST»'), findsOneWidget);
    expect(find.text('Солнечная ул, 42'), findsOneWidget);
    expect(find.text('Ежедневно: с 08:00 до 22:00'), findsOneWidget);
    expect(
      find.text('Доставка: 06 декабря, вс, срок хранения: 7 дней'),
      findsOneWidget,
    );
    expect(
      find.text(
        '${AppText.deliveryTerms}без примерки примерки и частичного выкупа 14 500 ₽',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        '${AppText.payMethods}на сайте, при получении наличными или банковской картой',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'the list selects the fuller store and search only moves the map',
    (tester) async {
      PickupPlace? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                picked = await Navigator.of(context).push<PickupPlace>(
                  MaterialPageRoute(
                    builder: (context) => PickupMapPage(
                      store: true,
                      showMap: false,
                      load: () async => readPickupGroups(
                        _stores,
                        items: const [PickupStockItem('43525', '')],
                        store: true,
                        shipmentCode: 'omni',
                      ),
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('pickup-search')), 'Салар');
      await tester.pump();
      await tester.tap(find.byKey(const Key('suggest-000004069')));
      await tester.pump();
      expect(find.byKey(const Key('pickup-select')), findsOneWidget);
      expect(picked, isNull);

      await tester.tap(find.byKey(const Key('pane-список')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('place-000004077')));
      await tester.pumpAndSettle();
      expect(picked?.id, '000004077');
    },
  );

  testWidgets(
    'the map stays under the list and a list suggestion opens its card',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PickupMapPage(
            store: true,
            showMap: false,
            load: () async => readPickupGroups(
              _stores,
              items: const [PickupStockItem('43525', '')],
              store: true,
              shipmentCode: 'omni',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pane-список')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pickup-list')), findsOneWidget);
      expect(find.text(AppText.mapKeyMissing), findsOneWidget);

      await tester.enterText(find.byKey(const Key('pickup-search')), 'Салар');
      await tester.pump();
      await tester.tap(find.byKey(const Key('suggest-000004069')));
      await tester.pump();
      expect(find.byKey(const Key('pickup-list')), findsNothing);
      expect(find.byKey(const Key('pickup-select')), findsOneWidget);

      await tester.tap(find.byKey(const Key('pane-список')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pickup-select')), findsNothing);
      await tester.tap(find.byKey(const Key('pane-карта')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pickup-select')), findsOneWidget);
    },
  );

  testWidgets('a pickup list keeps the same fields with fitting on', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PickupMapPage(
          store: false,
          showMap: false,
          origin: const Point(latitude: 1.05, longitude: 2),
          load: () async => readPickupGroups([
            {
              'tkName': 'CDEK',
              'services': ['fitting'],
              'pickupPoints': [
                {
                  'id': 'cdek-1',
                  'name': 'CDEK Постамат | длинное имя',
                  'address': 'ш. Петергофское, 98',
                  'workTime': 'Ежедневно: с 00:00 до 23:59',
                  'latitude': 1,
                  'longitude': 2,
                  'additionalInfo': {
                    'payments': 'на сайте, при получении картой',
                    'metro': 'Киевская',
                    'metroColor': '#008000',
                  },
                },
              ],
            },
          ], shipmentCode: 'pickup_sf'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pane-список')));
    await tester.pumpAndSettle();

    expect(find.text('ПУНКТ ВЫДАЧИ «CDEK»'), findsOneWidget);
    expect(find.text('Киевская'), findsOneWidget);
    expect(find.text('ш. Петергофское, 98'), findsOneWidget);
    expect(find.text('Ежедневно: с 00:00 до 23:59'), findsOneWidget);
    expect(
      find.textContaining('на сайте, при получении картой'),
      findsOneWidget,
    );
    expect(find.textContaining('CDEK Постамат'), findsNothing);
    expect(find.text(kmLabel(kmBetween(1.05, 2, 1, 2))!), findsOneWidget);
  });

  test('hours and payment come from additionalInfo when the point omits them', () {
    final groups = readPickupGroups([
      {
        'tkName': 'CDEK',
        'services': ['fitting'],
        'pickupPoints': [
          {
            'name': 'CDEK Постамат | Россия, Санкт-Петербург, Санкт-Петербург, ш. Петергофское, 98',
            'deliveryService': 'fulfillment',
            'id': 'cdek-SPB405',
            'latitude': 59.851666,
            'longitude': 30.093589,
            'address':
                'Россия, Санкт-Петербург, Санкт-Петербург, ш. Петергофское, 98',
            'tkName': 'cdek',
            'services': null,
            'additionalInfo': {
              'payments': 'на сайте, при получении картой',
              'workTime': 'Ежедневно: с 00:00 до 23:59',
              'storeDays': '3 дней',
            },
          },
        ],
      },
    ], shipmentCode: 'pickup_sf');
    final place = visiblePlaces(
      groups,
      fittingOnly: true,
      brands: const {},
    ).single;
    expect(place.slotTitle(store: false), 'Пункт выдачи «CDEK»');
    expect(
      place.address,
      'Россия, Санкт-Петербург, Санкт-Петербург, ш. Петергофское, 98',
    );
    expect(place.hours, 'Ежедневно: с 00:00 до 23:59');
    expect(place.payments, 'на сайте, при получении картой');
    expect(place.metro, isNull);
  });

  test('a shipment list is requested once until the city changes', () async {
    final api = _CheckoutApi();
    final container = _checkoutContainer(api);
    addTearDown(container.dispose);
    final checkout = await _checkout(container);

    await checkout.loadPoints(7, 'pickup_sf', items: const [], store: false);
    await checkout.loadPoints(7, 'pickup_sf', items: const [], store: false);
    expect(api.pointCalls, 1);

    await checkout.loadPoints(8, 'omni', items: const [], store: true);
    expect(api.pointCalls, 2);

    container.read(cityProvider.notifier).select(id: 10, name: 'Казань');
    await checkout.loadPoints(7, 'pickup_sf', items: const [], store: false);
    expect(api.pointCalls, 3);
  });

  test('a failed shipment list can be requested again', () async {
    final api = _CheckoutApi()..failPoints = true;
    final container = _checkoutContainer(api);
    addTearDown(container.dispose);
    final checkout = await _checkout(container);

    await expectLater(
      checkout.loadPoints(7, 'pickup_sf', items: const [], store: false),
      throwsA(isA<ApiException>()),
    );
    expect(api.pointCalls, 1);

    api.failPoints = false;
    final groups = await checkout.loadPoints(
      7,
      'pickup_sf',
      items: const [],
      store: false,
    );
    expect(groups, isNotEmpty);
    expect(api.pointCalls, 2);
  });

  test(
    'the next checkout does not restore a pickup cleared on leave',
    () async {
      final store = CheckoutStore.memory();
      const point = SavedPoint(
        id: 'point-1',
        shipmentCode: 'pickup_sf',
        deliveryCode: 'pickup',
        title: 'ПВЗ',
        address: 'ул. 1',
      );
      await store.write([point]);
      final api = _CheckoutApi();
      final first = _checkoutContainer(api, store: store);
      final checkout = await _checkout(first);
      expect(checkout.state.requireValue.draft.points['pickup_sf'], 'point-1');
      first.dispose();

      await store.write(const []);
      final second = _checkoutContainer(api, store: store);
      addTearDown(second.dispose);
      final again = await _checkout(second);
      expect(again.state.requireValue.draft.points, isEmpty);
      expect(again.state.requireValue.draft.deliveryCode, isNull);
    },
  );

  test('leaving checkout drops shipment lists', () async {
    final api = _CheckoutApi();
    final first = _checkoutContainer(api);
    final checkout = await _checkout(first);
    await checkout.loadPoints(7, 'pickup_sf', items: const [], store: false);
    first.dispose();

    final second = _checkoutContainer(api);
    addTearDown(second.dispose);
    final again = await _checkout(second);
    await again.loadPoints(7, 'pickup_sf', items: const [], store: false);
    expect(api.pointCalls, 2);
  });

  test('checkout starts with the promo code applied in the cart', () async {
    final api = _CheckoutApi();
    final container = _checkoutContainer(api);
    addTearDown(container.dispose);
    container.read(promoCodeProvider.notifier).set('tenn');
    final checkout = await _checkout(container);

    final first = jsonDecode(api.carts.first) as Map;
    expect((first['promotions'] as Map)['promoCode'], 'tenn');
    expect(checkout.state.requireValue.draft.promoCode, 'tenn');
  });

  test('a city change drops the old points and the saved list', () async {
    final store = CheckoutStore.memory();
    await store.write(const [
      SavedPoint(
        id: 'point-1',
        shipmentCode: 'pickup_sf',
        deliveryCode: 'pickup',
        title: 'ПВЗ',
        address: 'ул. 1',
      ),
    ]);
    final container = _checkoutContainer(_CheckoutApi(), store: store);
    addTearDown(container.dispose);
    final checkout = await _checkout(container);
    expect(checkout.state.requireValue.draft.points, isNotEmpty);

    container.read(cityProvider.notifier).select(id: 10, name: 'Казань');
    await pumpEventQueue();

    final state = checkout.state.requireValue;
    expect(state.draft.points, isEmpty);
    expect(state.draft.warehouses, isEmpty);
    expect(state.saved, isEmpty);
    expect(await store.read(), isEmpty);
  });

  test('a rejected promo code is not sent with the order', () {
    final data = readCheckout({
      ..._live,
      'basket': {
        ...(_live['basket'] as Map<String, Object?>),
        'promoError': 'Промокод не действителен',
      },
    });
    final draft = adoptDraft(
      const CheckoutDraft(
        deliveryCode: 'omni',
        paymentCode: 'sber',
        promoCode: 'BAD',
        points: {'omni': '1'},
      ),
      data,
    );

    final body = orderBody(
      data: data,
      draft: draft,
      name: 'Анна',
      email: 'a@b.ru',
      phone: '+79990000000',
      mailing: false,
    );
    expect(data.promoError, isNotNull);
    expect(body!['promocode'], '');
  });

  testWidgets('a free-typed street cannot be placed', (tester) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    var placed = 0;
    final base = _ready();
    final data = _data(
      items: base.data.items,
      deliveries: const [
        CheckoutDelivery(
          name: 'Курьером',
          id: 7,
          code: 'delivery',
          price: 0,
          selected: true,
          shipments: [
            CheckoutShipment(code: 'delivery_sf', name: '', offers: {}),
          ],
        ),
      ],
      payments: base.data.payments,
    ).withUser(base.data.user);
    await tester.pumpWidget(
      _app(
        CheckoutState(
          data: data,
          draft: const CheckoutDraft(
            deliveryCode: 'delivery',
            paymentCode: 'sber',
          ),
        ),
        onPlace: (_) async => placed++,
        loadAddresses: () async => const [],
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Пионерская, д 20');
    await tester.ensureVisible(find.byKey(const Key('pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay')));
    await tester.pumpAndSettle();

    expect(placed, 0);
    expect(find.text(AppText.addressInvalid), findsOneWidget);
  });

  testWidgets('a placed order cannot be placed again', (tester) async {
    var placed = 0;
    await tester.pumpWidget(_app(_ready(), onPlace: (_) async => placed++));

    await tester.ensureVisible(find.byKey(const Key('pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('pay')), warnIfMissed: false);
    await tester.pump();

    expect(placed, 1);
  });

  testWidgets('a payment that cannot open still ends on the final page', (
    tester,
  ) async {
    dotenv.loadFromString(envString: 'API_BASE_URL=https://example.test');
    UrlLauncherPlatform.instance = _BrokenLauncher();
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final bodies = <Map<String, Object?>>[];
    final small = _CountingBasket();
    final router = GoRouter(
      initialLocation: '/checkout',
      routes: [
        GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
        GoRoute(
          path: '/cart/final/:id',
          builder: (_, state) => Text('final ${state.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          checkoutProvider.overrideWith(() => _PlacingCheckout(bodies)),
          smallBasketProvider.overrideWith(() => small),
          checkoutStoreProvider.overrideWithValue(CheckoutStore.memory()),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay')));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(bodies, hasLength(1));
    expect(small.reloads, 1);
    expect(find.text('final 77'), findsOneWidget);
  });
}

class _BrokenLauncher extends UrlLauncherPlatform {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
  }
}

class _PlacingCheckout extends CheckoutController {
  _PlacingCheckout(this.bodies);

  final List<Map<String, Object?>> bodies;

  @override
  Future<CheckoutState> build() async => _ready();

  @override
  Future<List<PlacedOrder>> place(Map<String, Object?> body) async {
    bodies.add(body);
    return const [
      PlacedOrder(id: '77', url: 'https://pay.example/x', payed: false),
    ];
  }
}

class _CountingBasket extends SmallBasketController {
  var reloads = 0;

  @override
  Future<SmallBasket> build() async => const SmallBasket();

  @override
  Future<void> reload() async => reloads++;
}

CheckoutState _ready() {
  final base = _filled();
  return CheckoutState(
    data: base.data.withUser(
      const CheckoutUser(
        name: 'Анна',
        email: 'a@b.ru',
        phone: '+79990000000',
        mailing: false,
      ),
    ),
    draft: const CheckoutDraft(
      deliveryCode: 'pickup',
      paymentCode: 'sber',
      points: {'pickup_sf': 'p1'},
    ),
  );
}

Widget _app(
  CheckoutState state, {
  ValueChanged<CheckoutPayment>? onPayment,
  ValueChanged<bool>? onSaveCard,
  String? Function()? onMissing,
  Future<void> Function(Map<String, Object?> body)? onPlace,
  Future<List<CourierAddress>> Function()? loadAddresses,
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
      onPlace: onPlace,
      loadAddresses: loadAddresses,
    ),
  );
}

CheckoutState _filled({
  int quantity = 1,
  String size = 'XS',
  String? cardId,
  bool showError = false,
  bool refreshing = false,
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
    refreshing: refreshing,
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

const _stores = [
  {
    'tkName': 'omni',
    'services': <String>[],
    'pickupPoints': [
      {
        'name': 'Атриум',
        'id': '000004066',
        'latitude': 55.75,
        'longitude': 37.65,
        'address': 'Земляной Вал',
        'workTime': 'Ежедневно: с 10:00 до 23:00',
        'availableOffers': {
          'omni': {'43525': 1},
        },
        'productStocks': {'43525': 2},
        'additionalInfo': {'metro': 'Курская', 'metroColor': '#4169E1'},
      },
      {
        'name': 'Афимолл',
        'id': '000004077',
        'latitude': 55.74,
        'longitude': 37.53,
        'address': 'Пресненская наб.',
        'availableOffers': {
          'omni': {'43525': 1},
        },
        'productStocks': {'43525': 3},
        'additionalInfo': {'metro': 'Деловой центр'},
      },
      {
        'name': 'Саларис',
        'id': '000004069',
        'latitude': 55.62,
        'longitude': 37.42,
        'address': 'Киевское шоссе',
        'availableOffers': {
          'omni2': {'43525': 1},
        },
        'productStocks': null,
        'additionalInfo': {
          'dateFromFormatted': '2026-12-08',
          'payments': 'на сайте',
        },
      },
    ],
  },
];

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

ProviderContainer _checkoutContainer(_CheckoutApi api, {CheckoutStore? store}) {
  final session = ApiSession.memory();
  final dio = buildDio(session, baseUrl: 'https://example.test');
  dio.httpClientAdapter = api;
  return ProviderContainer(
    overrides: [
      apiSessionProvider.overrideWithValue(session),
      dioProvider.overrideWithValue(dio),
      checkoutStoreProvider.overrideWithValue(store ?? CheckoutStore.memory()),
    ],
  );
}

Future<CheckoutController> _checkout(ProviderContainer container) async {
  // The screen watches checkout. A bare read lets autoDispose drop the lists.
  container.listen(checkoutProvider, (_, _) {});
  await container.read(checkoutProvider.future);
  return container.read(checkoutProvider.notifier);
}

class _CheckoutApi implements HttpClientAdapter {
  var pointCalls = 0;
  var failPoints = false;
  final carts = <String>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    if (path == '/api/fuser') {
      return _json({'token': 'fuser', 'success': true});
    }
    if (path == '/api/cart') {
      carts.add(
        options.data is String
            ? options.data as String
            : jsonEncode(options.data),
      );
      return _json({
        'cityName': 'Москва',
        'basket': {'products': <Object>[], 'cantBuyProducts': <Object>[]},
        'deliveries': <Object>[],
        'payments': <Object>[],
      });
    }
    if (path.startsWith('/api/delivery/pickup-points/')) {
      pointCalls++;
      if (failPoints) return _json({'message': 'no'}, 500);
      return _json([
        {
          'tkName': '5post',
          'services': <String>[],
          'pickupPoints': [
            {'id': '42', 'name': 'ПВЗ', 'address': 'ул. 1'},
          ],
        },
      ]);
    }
    return _json({'message': 'no'}, 500);
  }

  ResponseBody _json(Object body, [int status = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
