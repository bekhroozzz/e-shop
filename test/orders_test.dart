import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/format.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/profile/orders.dart';
import 'package:idol/features/profile/orders_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('reads the live list, including null buyer fields', () {
    final page = readOrders(const {
      'orders': [
        {
          'id': 7001000223,
          'accountNumber': 'IDDEV17001000223',
          'online': true,
          'dateCreated': '2026-12-04 22:20:56',
          'statusName': 'Ожидает оплаты',
          'totalPrice': 14990,
          'paymentLink': '/api/pay-order/IDDEV17001000223/',
          'giftCardData': null,
          'buyerData': {'EMAIL': 'kenzo.su@bk.ru', 'ADDRESS': null},
          'items': [
            {
              'status': 'Не собран',
              'pictureUrl': 'https://test01.idol.ru/a.webp',
            },
          ],
        },
        {
          'id': 7001000088,
          'accountNumber': 'IDDEV17001000088',
          'online': true,
          'dateCreated': '2026-11-26 17:28:40',
          'statusName': 'Автоотменен',
          'totalPrice': 5000,
          'paymentLink': '',
          'giftCardData': {'status': 'NOT_PAID'},
          'items': [
            {'status': 'Собран', 'pictureUrl': ''},
          ],
        },
      ],
      'tabsList': {'online': 'Онлайн', 'offline': 'Магазин'},
      'pagination': {'total': 27, 'current': 1, 'pages': 2},
    }, tab: onlineTab);

    expect(page.tabs.map((tab) => tab.name), ['Онлайн', 'Магазин']);
    expect(page.page, 1);
    expect(page.pages, 2);

    final waiting = page.orders.first;
    expect(waiting.paymentLink, '/api/pay-order/IDDEV17001000223/');
    expect(waiting.giftCard, isFalse);
    expect(waiting.items.single.faded, isTrue);
    expect(dashAccountNumber(waiting.accountNumber), 'IDDE-V170-0100-0223');
    expect(waiting.dateLabel, '4 декабря 2026');
    expect(formatRubles(waiting.totalPrice), '14 990 ₽');

    final card = page.orders.last;
    expect(card.paymentLink, isNull);
    expect(card.giftCard, isTrue);
    expect(card.items.single.faded, isFalse);
    expect(card.items.single.pictureUrl, isNull);
    expect(card.dateLabel, '26 ноября 2026');
  });

  test('a body that is not an object fails', () {
    expect(
      () => readOrders(null, tab: onlineTab),
      throwsA(isA<ApiException>()),
    );
  });

  testWidgets('an empty online list offers the catalog', (tester) async {
    await _pump(
      tester,
      const OrdersState(tabs: [OrderTab(onlineTab, 'Онлайн')]),
    );
    expect(find.text(AppText.noOrders.toUpperCase()), findsOneWidget);
    expect(find.text('ПЕРЕЙТИ В КАТАЛОГ'), findsOneWidget);
  });

  testWidgets('an empty store list names retail purchases', (tester) async {
    await _pump(
      tester,
      const OrdersState(tab: storeTab, tabs: [OrderTab(storeTab, 'Магазин')]),
    );
    expect(find.text(AppText.noStoreOrders.toUpperCase()), findsOneWidget);
  });

  testWidgets('a waiting order shows the price, number and pay button', (
    tester,
  ) async {
    final opened = <int>[];
    final paid = <int>[];
    await _pump(
      tester,
      OrdersState(
        tabs: const [
          OrderTab(onlineTab, 'Онлайн'),
          OrderTab(storeTab, 'Магазин'),
        ],
        orders: [
          OrderCard(
            id: 7,
            accountNumber: 'IDDEV17001000223',
            online: true,
            statusName: 'Ожидает оплаты',
            totalPrice: 14990,
            dateLabel: '4 декабря 2026',
            giftCard: false,
            paymentLink: '/api/pay-order/IDDEV17001000223/',
            items: const [
              OrderThumb(pictureUrl: null, faded: false),
              OrderThumb(pictureUrl: null, faded: true),
            ],
          ),
        ],
      ),
      onOpen: (order) => opened.add(order.id),
      onPay: (order) => paid.add(order.id),
    );

    expect(find.text('ОЖИДАЕТ ОПЛАТЫ'), findsOneWidget);
    expect(find.text('14 990 ₽'), findsOneWidget);
    expect(find.text('IDDE-V170-0100-0223'), findsOneWidget);
    expect(find.text('4 декабря 2026'), findsOneWidget);
    expect(find.text('2 шт.'), findsOneWidget);
    expect(find.text('ОПЛАТИТЬ'), findsOneWidget);
    expect(find.text('Онлайн'), findsOneWidget);

    await tester.tap(find.text('ОЖИДАЕТ ОПЛАТЫ'));
    expect(opened, [7]);
    await tester.tap(find.text('ОПЛАТИТЬ'));
    expect(paid, [7]);
  });

  testWidgets('the next page loads when the list is not finished', (
    tester,
  ) async {
    var more = 0;
    await _pump(
      tester,
      const OrdersState(
        orders: [
          OrderCard(
            id: 1,
            accountNumber: 'IDDEV17001000223',
            online: false,
            statusName: 'Оформлен',
            totalPrice: 1000,
            dateLabel: null,
            giftCard: false,
            paymentLink: null,
            items: [],
          ),
        ],
        pages: 2,
      ),
      onMore: () => more++,
    );
    await tester.pump();
    expect(more, 1);
    expect(find.text('ОПЛАТИТЬ'), findsNothing);
    expect(find.text('IDDE-V170-0100-0223'), findsNothing);
  });

  testWidgets('a sideways fling opens the other tab', (tester) async {
    final opened = <String>[];
    await _pump(
      tester,
      const OrdersState(
        tabs: [OrderTab(onlineTab, 'Онлайн'), OrderTab(storeTab, 'Магазин')],
      ),
      onTab: opened.add,
    );

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 800);
    await tester.pumpAndSettle();
    expect(opened, [storeTab]);
  });
}

Future<void> _pump(
  WidgetTester tester,
  OrdersState data, {
  ValueChanged<OrderCard>? onOpen,
  ValueChanged<OrderCard>? onPay,
  VoidCallback? onMore,
  ValueChanged<String>? onTab,
}) {
  tester.view.physicalSize = const Size(390, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: OrdersView(
          data: data,
          onRefresh: () async {},
          onMore: onMore ?? () {},
          onTab: onTab ?? (_) {},
          onOpen: onOpen ?? (_) {},
          onPay: onPay ?? (_) {},
          onCatalog: () {},
          onRetry: () {},
        ),
      ),
    ),
  );
}
