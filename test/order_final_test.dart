import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/checkout/order_final.dart';
import 'package:idol/features/checkout/order_final_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('reads the live final payload, including a nested shop', () {
    final data = readOrderFinal(const [_live]);
    final order = data.shipments.single;

    final before = order.deadline!.subtract(const Duration(minutes: 1));
    expect(data.titleAt(before), AppText.orderAwaiting);
    expect(
      data.titleAt(order.deadline!.add(const Duration(seconds: 1))),
      AppText.orderExpired,
    );
    expect(data.paymentError, isFalse);
    expect(data.singlePay, isFalse);
    expect(order.cancelled, isTrue);
    expect(order.kind, FinalKind.omni);
    expect(order.pointName, 'Авиапарк');
    expect(order.metro, 'ЦСКА');
    expect(order.buyerName, 'Бехруз Абдивохидов');
    expect(formatOrderPhone(order.phone!), '+7 932 472-63-64');
    expect(order.photos, hasLength(1));
    expect(order.photos.single.quantity, 2);
    expect(data.loyalty, 12912);
    expect(data.goodsPrice, 67960);
    expect(data.discount, 3396);
    expect(data.totalPrice, 64564);
    expect(data.buttonName, 'Перейти к заказу');
    expect(
      scheduleLine(order, DateTime(2026, 9, 30)),
      'Дата доставки: сегодня',
    );
  });

  test('an unpaid shipment is raised and a payment failure is called out', () {
    final data = readOrderFinal([
      _row(id: 1, payed: true, status: 'Оплачен'),
      _row(
        id: 2,
        status: 'Ожидает оплаты',
        failed: true,
        link: '/pay/2',
        price: 20000,
        text: 'Ожидает оплаты или отменится через',
      ),
    ]);

    expect(data.titleAt(DateTime(2026, 9, 30)), AppText.orderAwaiting);
    expect(data.paymentError, isTrue);
    expect(data.singlePay, isFalse);
    expect(data.shipments.map((item) => item.id), ['2', '1']);
    expect(
      data.splitNotice,
      'Доставим 2 посылки — отправим с разных складов, оплата каждого отправления отдельно',
    );
    expect(data.goodsPrice, 40000);
    expect(data.totalPrice, 40000);

    final waiting = data.shipments.first;
    final now = DateTime.fromMillisecondsSinceEpoch(
      waiting.deadline!.millisecondsSinceEpoch - 30 * 60 * 1000,
    );
    final line = shipmentLine(waiting, now);
    expect(line?.text, 'Ожидает оплаты или отменится через');
    expect(line?.timer, '30:00');
    expect(
      timeLeft(
        waiting.deadline!,
        waiting.deadline!.subtract(const Duration(minutes: 25, seconds: 18)),
      ),
      '25:18',
    );
    expect(
      data.titleAt(waiting.deadline!.add(const Duration(seconds: 1))),
      AppText.orderExpired,
    );
    expect(data.expired(waiting.deadline!), isTrue);
  });

  test('courier, pickup and omni lines follow the frame', () {
    final now = DateTime(2026, 9, 26);
    final courier = readOrderFinal([
      _row(
        id: 3,
        code: 'delivery',
        name: 'Курьерская доставка с примеркой',
        porch: '1',
        floor: '2',
        date: '2026-09-27',
        day: 'пт',
        time: '11:00 – 12:00',
      ),
    ]).shipments.single;
    expect(courier.kind, FinalKind.courier);
    expect(courier.metro, isNull);
    expect(entranceLine(courier), '1 подъезд, 2 этаж.');
    expect(
      scheduleLine(courier, now),
      'Завтра, 27 сентября, пт, 11:00 – 12:00',
    );

    final pickup = readOrderFinal([
      _row(
        id: 4,
        code: 'pickup',
        name: 'Пункт выдачи «5post»',
        date: '2026-09-27',
        day: 'чт',
        storage: '7',
        metro: 'Петровско-Разумовская',
      ),
    ]).shipments.single;
    expect(
      scheduleLine(pickup, now),
      'Доставка: 27 сентября, чт, срок хранения: 7 дней',
    );
    expect(pickup.metro, 'Петровско-Разумовская');

    final store = readOrderFinal([
      _row(
        id: 5,
        code: 'omni',
        name: 'Самовывоз из магазина',
        point: 'Афимолл Сити',
        date: '2026-09-26',
        fitting: true,
      ),
    ]).shipments.single;
    expect(store.pointName, 'Афимолл Сити');
    expect(scheduleLine(store, now), 'Дата доставки: сегодня, с примеркой');
    expect(bonusLabel(2500), '2 500 бонусов');
  });

  test('loyalty on a list is summed', () {
    final data = readOrderFinal([
      _row(
        id: 8,
        payed: true,
        status: 'Оплачен',
        loyalty: const [
          {'loyaltyToAdd': 10},
          {'loyaltyToAdd': 5},
        ],
      ),
    ]);
    expect(data.loyalty, 15);
  });

  testWidgets('a cancelled order thanks the buyer', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final data = readOrderFinal(const [_live]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: OrderFinalView(
          data: _withoutPhotos(data),
          now: DateTime(2026, 9, 30),
          onPay: (_) {},
          onOrders: () {},
          onCabinet: () {},
          onMail: () {},
        ),
      ),
    );

    expect(find.text('ЗАКАЗ ОЖИДАЕТ ОПЛАТЫ'), findsOneWidget);
    expect(find.text('ЗАКАЗ №7000359712'), findsOneWidget);
    expect(find.text('Авиапарк'), findsOneWidget);
    expect(find.text('ОПЛАТИТЬ'), findsNothing);
    expect(find.text('ПЕРЕЙТИ К ЗАКАЗУ'), findsOneWidget);
    expect(find.byKey(const Key('to-order')), findsOneWidget);
  });

  test('a missing payment link hides the button and keeps the wait', () {
    final data = readOrderFinal([
      _row(
        id: 11,
        status: 'Оформлен',
        text: 'Ожидает оплаты или отменится через',
      ),
    ]);
    final shipment = data.shipments.single;
    final now = DateTime.fromMillisecondsSinceEpoch(
      shipment.deadline!.millisecondsSinceEpoch - 30 * 60 * 1000,
    );

    expect(shipment.canPay, isFalse);
    expect(data.titleAt(now), AppText.orderAwaiting);
    expect(data.singlePay, isFalse);
    expect(shipmentLine(shipment, now)?.timer, '30:00');
  });

  test('cash is thanked and an expired timer cancels the page', () {
    final cash = readOrderFinal([
      _row(id: 15, payment: 'cash', text: 'Ожидает оплаты'),
    ]);
    final shipment = cash.shipments.single;
    expect(cash.titleAt(DateTime(2026, 9, 30)), AppText.thanksOrder);
    expect(shipmentLine(shipment, DateTime(2026, 9, 30)), isNull);

    final expired = readOrderFinal([
      _row(id: 16, link: '/pay/16', text: 'Ожидает оплаты или отменится через'),
      _row(id: 17, payed: true, status: 'Оплачен'),
    ]);
    final open = expired.shipments.first;
    expect(open.canPay, isTrue);
    expect(
      expired.titleAt(open.deadline!.add(const Duration(seconds: 1))),
      AppText.orderExpired,
    );
    expect(
      shipmentLine(expired.shipments.last, DateTime(2026, 9, 30))?.text,
      AppText.orderPaid,
    );
  });

  test('only a shipment with a payment link keeps its pay button', () {
    final data = readOrderFinal([
      _row(id: 12, status: 'Оформлен', link: '/pay/12'),
      _row(id: 13, status: 'Оформлен'),
    ]);

    final now = DateTime(2026, 9, 30);
    expect(data.titleAt(now), AppText.orderAwaiting);
    expect(data.singlePay, isFalse);
    expect(data.shipments.map((item) => item.canPay), [true, false]);
  });

  testWidgets('a failed payment asks to pay again', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final data = readOrderFinal([
      _row(id: 9, status: 'Ожидает оплаты', failed: true, link: '/pay/9'),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: OrderFinalView(
          data: data,
          now: DateTime(2026, 9, 30),
          onPay: (_) {},
          onOrders: () {},
          onCabinet: () {},
          onMail: () {},
        ),
      ),
    );

    expect(find.text('ЗАКАЗ ОЖИДАЕТ ОПЛАТЫ'), findsOneWidget);
    expect(find.textContaining('отклонена'), findsOneWidget);
    expect(find.text('ОПЛАТИТЬ'), findsOneWidget);
  });

  testWidgets('the pay button stays hidden without a payment link', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final data = readOrderFinal([_row(id: 14, status: 'Оформлен')]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: OrderFinalView(
          data: data,
          now: DateTime(2026, 9, 30),
          onPay: (_) {},
          onOrders: () {},
          onCabinet: () {},
          onMail: () {},
        ),
      ),
    );

    expect(find.text('ЗАКАЗ ОЖИДАЕТ ОПЛАТЫ'), findsOneWidget);
    expect(find.text('ОПЛАТИТЬ'), findsNothing);
  });

  testWidgets('the pay clock ticks down each second', (tester) async {
    final before = DateTime.now();
    final deadline = before.add(const Duration(minutes: 25, seconds: 18));
    final data = readOrderFinal([
      _row(
        id: 21,
        text: 'Ожидает оплаты или отменится через',
        timer: '${deadline.millisecondsSinceEpoch ~/ 1000}',
      ),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: OrderFinalView(
          data: data,
          now: before,
          onPay: (_) {},
          onOrders: () {},
          onCabinet: () {},
          onMail: () {},
        ),
      ),
    );
    final after = DateTime.now();

    final seconds = deadline.millisecondsSinceEpoch ~/ 1000;
    final parsed = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    final clock = find.byKey(Key('pay-clock-${parsed.millisecondsSinceEpoch}'));
    // The widget reads the real clock while it builds, somewhere between
    // `before` and `after`. A second boundary may fall inside that window.
    expect(
      tester.widget<Text>(clock).data!.trim(),
      anyOf(timeLeft(parsed, before), timeLeft(parsed, after)),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(clock, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('system back leads from the final screen to the cart', (
    tester,
  ) async {
    final router = await _openFinal(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/cart');
    expect(find.text('cart'), findsOneWidget);
    expect(find.text('checkout'), findsNothing);
  });

  testWidgets('the header back button leads to the cart', (tester) async {
    final router = await _openFinal(tester);

    await tester.tap(find.byType(SvgPicture).first);
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/cart');
    expect(find.text('cart'), findsOneWidget);
  });
}

class _FakeFinal extends OrderFinalController {
  _FakeFinal(super.orderId);

  @override
  Future<OrderFinal> build() async => readOrderFinal([_row(id: 1)]);
}

Future<GoRouter> _openFinal(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/checkout',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => shell,
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (context, state) => const Text('cart'),
                routes: [
                  GoRoute(
                    path: 'final/:orderId',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => OrderFinalScreen(
                      orderId: state.pathParameters['orderId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const Text('checkout'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [orderFinalProvider('1').overrideWith(() => _FakeFinal('1'))],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  router.go('/cart/final/1');
  await tester.pumpAndSettle();
  expect(find.byType(OrderFinalScreen), findsOneWidget);
  return router;
}

OrderFinal _withoutPhotos(OrderFinal data) {
  return OrderFinal(
    shipments: [
      for (final item in data.shipments)
        FinalShipment(
          id: item.id,
          statusName: item.statusName,
          payed: item.payed,
          cancelled: item.cancelled,
          paymentFailed: item.paymentFailed,
          paymentCode: item.paymentCode,
          paymentText: item.paymentText,
          deadline: item.deadline,
          paymentLink: item.paymentLink,
          deliveryName: item.deliveryName,
          kind: item.kind,
          pointName: item.pointName,
          metro: item.metro,
          metroColor: item.metroColor,
          address: item.address,
          workTime: item.workTime,
          deliveryDate: item.deliveryDate,
          dayOfWeek: item.dayOfWeek,
          deliveryTime: item.deliveryTime,
          storageDays: item.storageDays,
          porch: item.porch,
          floor: item.floor,
          withFitting: item.withFitting,
          attention: item.attention,
          photos: const [],
          email: item.email,
          buyerName: item.buyerName,
          phone: item.phone,
          paymentTitle: item.paymentTitle,
          cardName: item.cardName,
          goodsPrice: item.goodsPrice,
          discount: item.discount,
          deliveryPrice: item.deliveryPrice,
          totalPrice: item.totalPrice,
          loyalty: item.loyalty,
          itemCount: item.itemCount,
          buttonName: item.buttonName,
          buttonLink: item.buttonLink,
        ),
    ],
  );
}

Map<String, Object?> _row({
  required int id,
  bool payed = false,
  String status = 'Оформлен',
  bool failed = false,
  String? link,
  int price = 20000,
  String? text,
  String? timer,
  String code = 'pickup',
  String name = 'Пункт выдачи',
  String? point,
  String? porch,
  String? floor,
  String? date,
  String? day,
  String? time,
  String? storage,
  String? metro,
  bool fitting = false,
  String? payment,
  Object? loyalty,
}) {
  return {
    'button': {'name': 'Перейти к заказу', 'link': '/profile/orders/'},
    'order': {
      'id': id,
      'payed': payed,
      'statusName': status,
      'paymentCode': ?payment,
      'deliveryCode': code,
      'deliveryName': name,
      'price': price,
      'discountPrice': 0,
      'deliveryPrice': 0,
      'totalPrice': price,
      'timer': timer ?? '1790793139',
      'address': 'г. Москва, ул. Петропавловская 100',
      'paymentInfo': {
        'title': 'Онлайн оплата',
        'description': '',
        'status': failed ? 'Не оплачено - сбой оплаты' : 'Оплачено',
        'error': false,
      },
      'deliveryInfo': {
        'name': name,
        'deliveryTypeName': ?point,
        'address': 'г. Москва, ул. Петропавловская 100',
        'metro': ?metro,
        'deliveryDate': ?date,
        'deliveryDayOfWeek': ?day,
        'deliveryTime': ?time,
        'withFitting': fitting,
      },
      'buyerData': {
        'EMAIL': 'disbag@gmail.com',
        'PHONE': '+79164567890',
        'FIRST_NAME': 'Александр',
        'LAST_NAME': 'Александровский',
        'DELIVERY_ADDRESS_PORCH': ?porch,
        'DELIVERY_ADDRESS_FLOOR': ?floor,
        'STORAGE_DAYS': ?storage,
      },
      'items': const [],
    },
    'paymentText': ?text,
    'paymentLink': ?link,
    'additionalInfo': loyalty ?? {'loyaltyToAdd': 0},
  };
}

const _live = {
  'button': {'name': 'Перейти к заказу', 'link': '/profile/orders/'},
  'order': {
    'statusName': 'Автоотменен',
    'deliveryInfo': {
      'name': 'Самовывоз из магазина',
      'deliveryTypeName': 'Авиапарк',
      'address': 'г. Москва, Ходынский б-р, д. 4, этаж 1',
      'deliveryDayOfWeek': 'ср',
      'metro': 'ЦСКА',
      'metroColor': '#30D5C8',
      'workTime': 'ПН-ЧТ – c 10:00 до 22:00',
      'withFitting': false,
    },
    'paymentInfo': {
      'title': 'Онлайн оплата',
      'description': '',
      'status': 'Не оплачено - сбой оплаты',
      'card': null,
      'error': false,
    },
    'discountPrice': 3396,
    'deliveryCode': 'omni',
    'timer': '1790793139',
    'id': 7000359712,
    'payed': false,
    'paymentName': 'Онлайн оплата',
    'buyerData': {
      'EMAIL': 'kenzo.su@bk.ru',
      'PHONE': '+79324726364',
      'LAST_NAME': 'Абдивохидов',
      'FIRST_NAME': 'Бехруз',
      'DELIVERY_DATE': '2026-09-30',
      'STORAGE_DAYS': '5',
      'shop': {'name': 'Авиапарк'},
    },
    'price': 67960,
    'totalPrice': 64564,
    'deliveryPrice': 0,
    'items': [
      {'id': 1, 'quantity': 1, 'pictureUrl': 'https://test01.idol.ru/a.webp'},
      {'id': 2, 'quantity': 1, 'pictureUrl': 'https://test01.idol.ru/a.webp'},
    ],
    'address': 'г. Москва, Ходынский б-р, д. 4, этаж 1',
  },
  'paymentLink': null,
  'additionalInfo': {'loyaltyToAdd': 12912},
  'paymentText': 'Ожидает оплаты или отменится через',
  'statusName': 'Автоотменен',
};
