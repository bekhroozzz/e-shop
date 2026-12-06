import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/core/widgets/app_text_field.dart';
import 'package:idol/features/checkout/checkout.dart';
import 'package:idol/features/checkout/courier.dart';
import 'package:idol/features/checkout/courier_form.dart';
import 'package:idol/web_pages.dart';

void main() {
  test('russian post uses the address form and its own code', () {
    expect(isCourier('delivery'), isTrue);
    expect(isCourier('post'), isTrue);
    expect(isCourier('pickup'), isFalse);
  });

  test('saved profile becomes an address with kladr ids', () {
    final addresses = readCourierAddresses({
      'profiles': [
        {
          'id': 21272,
          'name': 'г Санкт-Петербург, ул Крюкова, д 4, кв 23',
          'properties': [
            {'code': 'DELIVERY_ADDRESS_CITY', 'value': 'Санкт-Петербург'},
            {'code': 'DELIVERY_ADDRESS_CITY_ID', 'value': '7800000000000'},
            {'code': 'DELIVERY_ADDRESS_STREET', 'value': 'Крюкова'},
            {
              'code': 'DELIVERY_ADDRESS_STREET_ID',
              'value': '78000000000064700',
            },
            {'code': 'DELIVERY_ADDRESS_HOUSE', 'value': '4'},
            {'code': 'DELIVERY_ADDRESS_HOUSE_ID', 'value': '78000000000064700'},
            {'code': 'DELIVERY_ADDRESS_APARTMENT', 'value': '23'},
            {'code': 'DELIVERY_ADDRESS_ZIPCODE', 'value': '197227'},
          ],
        },
      ],
    });
    expect(addresses, hasLength(1));
    expect(addresses.single.zipcode, '197227');
    expect(addresses.single.street, 'Крюкова');
    expect(addresses.single.house, '4');
    expect(addresses.single.cityId, '7800000000000');
    expect(addresses.single.streetLine, 'ул. Крюкова, д. 4');
  });

  test('a house suggestion keeps the kladr ids', () {
    final hits = readAddressHits({
      'suggestions': [
        {
          'value': 'г Санкт-Петербург, ул Крюкова, д 4',
          'data': {
            'city': 'Санкт-Петербург',
            'city_kladr_id': '7800000000000',
            'street': 'Крюкова',
            'street_kladr_id': '78000000000064700',
            'house': '4',
            'house_kladr_id': null,
            'kladr_id': '78000000000064700',
          },
        },
      ],
    });
    final hit = hits.single;
    expect(hit.streetLine, 'ул Крюкова, д 4');
    expect(hit.buildingId, '78000000000064700');
    expect(hit.streetKladrId, '78000000000064700');
    final body = dadataBody(
      query: dadataQuery('Санкт-Петербург', 'Крюкова 4'),
      cityKladrId: '7800000000000',
      region: 'Ленинградская',
    );
    expect(body['query'], 'г Санкт-Петербург, Крюкова 4');
    expect(
      dadataQuery('Санкт-Петербург и ЛО', 'крю'),
      'г Санкт-Петербург, крю',
    );
    expect(dadataQuery('Москва и область', 'арбат'), 'г Москва, арбат');
    expect(dadataRegion('Санкт-Петербург и ЛО'), 'ленинградская');
    expect(dadataRegion('Москва'), 'московская');
    expect(dadataRegion('Москва и область'), 'московская');
    expect(dadataRegion('Казань'), '');
    expect(body['cityKladrId'], '7800000000000');
    expect(body['region'], 'ленинградская');
    expect(body.containsKey('restrict_value'), isFalse);
    expect(body.containsKey('type'), isFalse);
    final open = dadataBody(query: 'Крюкова', cityKladrId: '', region: '');
    expect(open.containsKey('locations'), isFalse);
    final locations = body['locations'] as List;
    expect((locations.single as Map)['kladr_id'], '7800000000000');
  });

  test('a suggestion keeps zipcode, region and the block', () {
    final hit = readAddressHits({
      'suggestions': [
        {
          'value': 'г Москва, ул Арбат, д 7 к 2',
          'data': {
            'postal_code': '119019',
            'region': 'Москва',
            'city': 'Москва',
            'street': 'Арбат',
            'house': '7',
            'block_type': 'к',
            'block': '2',
          },
        },
        {
          'value': 'г Москва, ул Арбат, д 9',
          'data': {'street': 'Арбат', 'house': '9'},
        },
      ],
    });
    expect(hit.first.zipcode, '119019');
    expect(hit.first.region, 'Москва');
    expect(hit.first.houseWithBlock, '7 к 2');
    expect(hit.last.zipcode, isEmpty);
    expect(hit.last.houseWithBlock, '9');
  });

  test('street line needs a house', () {
    expect(splitStreetLine('Пионерская'), isNull);
    final parsed = splitStreetLine('ул. Пионерская, д. 20');
    expect(parsed?.street, 'Пионерская');
    expect(parsed?.house, '20');
  });

  test('intervals split express and keep a same-day list', () {
    final parsed = readCourierIntervals({
      'byShipments': [
        {
          'deliveryCode': 'delivery_sf',
          'intervals': [
            {
              'from': '09:00',
              'to': '16:00',
              'date': '2026-12-03',
              'service': ['fitting', 'partialDelivery'],
              'shipments': [
                {'id': 'slot-1'},
              ],
            },
          ],
        },
        {
          'deliveryCode': 'delivery_express',
          'intervals': [
            {
              'from': '12:00',
              'to': '15:00',
              'date': '2026-12-02',
              'price': 1500,
              'service': ['express'],
              'shipments': [
                {'id': 'fast'},
              ],
            },
          ],
        },
      ],
      'combined': [
        {
          'from': '10:00',
          'to': '18:00',
          'date': '2026-12-05',
          'service': ['fitting'],
          'shipments': [
            {'id': 'both'},
          ],
        },
      ],
    });
    expect(parsed.shipments.single.slots.single.fitting, isTrue);
    expect(parsed.shipments.single.slots.single.partial, isTrue);
    expect(parsed.express.single.price, 1500);
    expect(parsed.combined.single.id, 'both');
    expect(parsed.hasRegular, isTrue);
    expect(
      expressLine(parsed.express.single, today: DateTime(2026, 12, 2)),
      'Сегодня, 1 500 ₽',
    );
  });

  test('two parcels keep their own ids inside one combined window', () {
    final parsed = readCourierIntervals({
      'byShipments': [
        {
          'deliveryCode': 'delivery_sf',
          'intervals': [
            {
              'from': '09:00',
              'to': '16:00',
              'date': '2026-12-04',
              'service': ['fitting', 'partialDelivery'],
              'shipments': [
                {
                  'id': 'rEDkSjdm',
                  'deliveryCode': 'delivery_sf',
                  'from': '09:00',
                  'to': '16:00',
                },
              ],
            },
          ],
        },
        {
          'deliveryCode': 'delivery_sfs',
          'intervals': [
            {
              'from': '10:00',
              'to': '14:00',
              'date': '2026-12-05',
              'service': ['fitting', 'partialDelivery'],
              'shipments': [
                {
                  'id': 'zjh8GBy_',
                  'deliveryCode': 'delivery_sfs',
                  'from': '10:00',
                  'to': '14:00',
                },
              ],
            },
          ],
        },
      ],
      'combined': [
        {
          'from': '09:00',
          'to': '16:00',
          'date': '2026-12-05',
          'service': ['fitting', 'partialDelivery'],
          'shipments': [
            {
              'id': 'xYiYkrEC',
              'deliveryCode': 'delivery_sf',
              'from': '09:00',
              'to': '16:00',
            },
            {
              'id': 'zjh8GBy_',
              'deliveryCode': 'delivery_sfs',
              'from': '10:00',
              'to': '14:00',
            },
          ],
        },
      ],
    });
    expect(parsed.shipments.map((group) => group.code), [
      'delivery_sf',
      'delivery_sfs',
    ]);
    expect(nearestDate(parsed.shipments.first.slots), '2026-12-04');
    expect(nearestDate(parsed.shipments.last.slots), '2026-12-05');
    final shared = parsed.combined.single;
    expect(shared.range, '09:00 - 16:00');
    expect(shared.date, '2026-12-05');
    expect(
      shared.parts.map(
        (part) => '${part.code}:${part.id}:${part.from}-${part.to}',
      ),
      ['delivery_sf:xYiYkrEC:09:00-16:00', 'delivery_sfs:zjh8GBy_:10:00-14:00'],
    );
    expect(
      intervalsBody(
        city: 'Санкт-Петербург',
        cityId: '7800000000000',
        street: 'Крюкова',
        streetId: '78000000000064700',
        building: '4',
        buildingId: '78000000000064700',
        fullAddress: 'г Санкт-Петербург, ул Крюкова, д 4, кв 23',
        deliveryTypes: const ['delivery_sf', 'delivery_sfs'],
      )['deliveryTypes'],
      ['delivery_sf', 'delivery_sfs'],
    );
  });

  test('a gone time is not the same as a gone date', () {
    final kept = CourierSlot(
      date: '2026-12-03',
      from: '09:00',
      to: '16:00',
      fitting: true,
      partial: false,
    );
    final other = CourierSlot(
      date: '2026-12-03',
      from: '10:00',
      to: '17:00',
      fitting: true,
      partial: false,
    );
    expect(slotGap(date: kept.date, time: kept, slots: [other]), SlotGap.time);
    expect(slotMessage(SlotGap.time), AppText.timeGone);
    expect(
      slotGap(date: '2026-12-01', time: kept, slots: [other]),
      SlotGap.both,
    );
    expect(slotMessage(SlotGap.both), AppText.slotGone);
    expect(
      slotGap(date: '2026-12-01', time: null, slots: [other]),
      SlotGap.date,
    );
  });

  test('goods outside every shipment are the faded ones', () {
    const delivery = CheckoutDelivery(
      name: 'Курьером',
      id: 7,
      code: 'delivery',
      price: 0,
      selected: true,
      shipments: [
        CheckoutShipment(code: 'delivery_sf', name: '', offers: {'1': 1}),
        CheckoutShipment(code: 'delivery_sf2', name: '', offers: {'2': 1}),
      ],
    );
    final left = courierLeftOut(delivery, const [
      CheckoutItem(
        productId: 1,
        name: 'а',
        picture: '',
        quantity: 1,
        size: '',
        canBuy: true,
      ),
      CheckoutItem(
        productId: 3,
        name: 'б',
        picture: '',
        quantity: 1,
        size: '',
        canBuy: true,
      ),
    ]);
    expect(left.single.productId, 3);
  });

  testWidgets('suggestions start at three letters', (tester) async {
    String? asked;
    await tester.pumpWidget(
      _form(
        GlobalKey(),
        intervals: _oneDay(),
        addresses: const [],
        suggest: (query) async {
          asked = query;
          return const [];
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'кр');
    await tester.pump(const Duration(milliseconds: 450));
    expect(asked, isNull);
    await tester.enterText(find.byType(TextField).first, 'крю');
    await tester.pump(const Duration(milliseconds: 450));
    expect(asked, 'г Санкт-Петербург, крю');
  });

  testWidgets('picking a suggestion sends its kladr to intervals', (
    tester,
  ) async {
    Map<String, Object?>? sent;
    await tester.pumpWidget(
      _form(
        GlobalKey(),
        intervals: _oneDay(),
        addresses: const [],
        suggest: (query) async => query.contains('Крюкова')
            ? readAddressHits({
                'suggestions': [
                  {
                    'value': 'г Санкт-Петербург, ул Крюкова, д 4',
                    'data': {
                      'city': 'Санкт-Петербург',
                      'city_kladr_id': '7800000000000',
                      'street': 'Крюкова',
                      'street_kladr_id': '78000000000064700',
                      'house': '4',
                      'kladr_id': '78000000000064700',
                    },
                  },
                ],
              })
            : const [],
        onIntervals: (body) => sent = body,
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Крюкова 4');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    await tester.tap(find.text('г Санкт-Петербург, ул Крюкова, д 4'));
    await tester.pumpAndSettle();
    expect(sent?['streetId'], '78000000000064700');
    expect(sent?['buildingId'], '78000000000064700');
    expect(sent?['cityId'], '7800000000000');
    expect(sent?['building'], '4');
  });

  testWidgets('a saved address keeps the detail fields on one line', (
    tester,
  ) async {
    await tester.pumpWidget(_form(GlobalKey(), intervals: _oneDay()));
    await tester.pumpAndSettle();
    final boxes = tester.renderObjectList<RenderBox>(find.byType(AppTextField));
    final heights = [for (final box in boxes) box.size.height];
    final widths = [for (final box in boxes.take(3)) box.size.width];
    expect(heights, hasLength(4));
    expect(heights.toSet(), hasLength(1));
    expect(widths[0], widths[1]);
    expect(widths[1], widths[2]);
    expect(find.text('КВАРТИРА'), findsOneWidget);
  });

  testWidgets('nearest day is filled and pay asks for a time', (tester) async {
    final form = GlobalKey<CourierFormState>();
    await tester.pumpWidget(_form(form, intervals: _oneDay()));
    await tester.pumpAndSettle();
    expect(find.text('ул. Пионерская, д. 20, кв. 101'), findsOneWidget);
    expect(find.text(courierDateLabel('2026-12-03')), findsOneWidget);
    expect(find.text(AppText.chooseTime), findsOneWidget);
    expect(find.text(AppText.shipmentUnavailable), findsOneWidget);
    expect(await form.currentState!.markMissing(), 'courier-time-delivery_sf');
    await tester.pump();
    await tester.tap(find.text(AppText.chooseTime));
    await tester.pumpAndSettle();
    await tester.tap(find.text('09:00 - 16:00'));
    await tester.pumpAndSettle();
    expect(find.text(AppText.withFittingOnly), findsOneWidget);
    expect(await form.currentState!.markMissing(), isNull);
  });

  testWidgets('express on its own hides the date', (tester) async {
    await tester.pumpWidget(
      _form(
        GlobalKey(),
        intervals: CourierIntervals(
          shipments: const [],
          combined: const [],
          express: [
            CourierSlot(
              date: '2026-12-02',
              from: '12:00',
              to: '15:00',
              fitting: false,
              partial: false,
              price: 1500,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppText.expressTitle.toUpperCase()), findsOneWidget);
    expect(find.text(AppText.chooseTime), findsNothing);
    expect(find.byKey(const Key('courier-express')), findsOneWidget);
  });

  testWidgets('a missing interval paints the street', (tester) async {
    final form = GlobalKey<CourierFormState>();
    await tester.pumpWidget(
      _form(
        form,
        intervals: const CourierIntervals(
          shipments: [],
          combined: [],
          express: [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppText.courierUnavailable), findsOneWidget);
    expect(await form.currentState!.markMissing(), 'courier-street');
  });

  testWidgets('a saved address is ordered with zipcode and region', (
    tester,
  ) async {
    final form = GlobalKey<CourierFormState>();
    await tester.pumpWidget(_form(form, intervals: _oneDay()));
    await tester.pumpAndSettle();
    final address = form.currentState!.place().address;
    expect(address['zipcode'], '190000');
    expect(address['region'], 'Ленинградская область');
    expect(address['city'], 'Санкт-Петербург');
    expect(address['street'], 'Пионерская');
    expect(address['house'], '20');
  });

  testWidgets('a saved address without a zipcode cannot be placed', (
    tester,
  ) async {
    final form = GlobalKey<CourierFormState>();
    await tester.pumpWidget(
      _form(
        form,
        intervals: _oneDay(),
        addresses: const [
          CourierAddress(
            name: 'ул. Пионерская, д. 20',
            city: 'Санкт-Петербург',
            street: 'Пионерская',
            house: '20',
            apartment: '',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(await form.currentState!.markMissing(), 'courier-street');
    await tester.pump();
    expect(find.text(AppText.addressInvalid), findsOneWidget);
  });

  testWidgets('a suggestion is ordered with zipcode, region and block', (
    tester,
  ) async {
    final form = GlobalKey<CourierFormState>();
    await tester.pumpWidget(
      _form(
        form,
        intervals: _oneDay(),
        addresses: const [],
        suggest: (query) async => readAddressHits({
          'suggestions': [
            {
              'value': 'г Москва, ул Арбат, д 7 к 2',
              'data': {
                'postal_code': '119019',
                'region': 'Москва',
                'city': 'Москва',
                'street': 'Арбат',
                'house': '7',
                'block_type': 'к',
                'block': '2',
              },
            },
          ],
        }),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Арбат 7');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    await tester.tap(find.text('г Москва, ул Арбат, д 7 к 2'));
    await tester.pumpAndSettle();
    final address = form.currentState!.place().address;
    expect(address['zipcode'], '119019');
    expect(address['region'], 'Москва');
    expect(address['city'], 'Москва');
    expect(address['street'], 'Арбат');
    expect(address['house'], '7 к 2');
  });

  testWidgets('a suggestion without a zipcode cannot be placed', (
    tester,
  ) async {
    final form = GlobalKey<CourierFormState>();
    await tester.pumpWidget(
      _form(
        form,
        intervals: _oneDay(),
        addresses: const [],
        suggest: (query) async => readAddressHits({
          'suggestions': [
            {
              'value': 'г Москва, ул Арбат, д 9',
              'data': {
                'region': 'Москва',
                'city': 'Москва',
                'street': 'Арбат',
                'house': '9',
              },
            },
          ],
        }),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Арбат 9');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    await tester.tap(find.text('г Москва, ул Арбат, д 9'));
    await tester.pumpAndSettle();
    expect(await form.currentState!.markMissing(), 'courier-street');
  });

  testWidgets('a free-typed street cannot be placed', (tester) async {
    final form = GlobalKey<CourierFormState>();
    await tester.pumpWidget(
      _form(form, intervals: _oneDay(), addresses: const []),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Пионерская, д 20');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(await form.currentState!.markMissing(), 'courier-street');
    await tester.pump();
    expect(find.text(AppText.addressInvalid), findsOneWidget);
  });

  testWidgets('two shipments can share one day', (tester) async {
    await tester.pumpWidget(_form(GlobalKey(), intervals: _twoDays()));
    await tester.pumpAndSettle();
    expect(find.text(AppText.faster.toUpperCase()), findsOneWidget);
    expect(find.text(AppText.sameDay.toUpperCase()), findsOneWidget);
    expect(find.text('ДОСТАВКА №1'), findsOneWidget);
    expect(find.text('ДОСТАВКА №2'), findsOneWidget);
    await tester.tap(find.text(AppText.sameDay.toUpperCase()));
    await tester.pumpAndSettle();
    expect(find.text('ВАШИ ТОВАРЫ'), findsOneWidget);
    expect(find.text('ДОСТАВКА №1'), findsNothing);
  });

  testWidgets('a chosen time that left the list is named', (tester) async {
    var call = 0;
    final form = GlobalKey<CourierFormState>();
    await tester.pumpWidget(
      _form(
        form,
        intervals: _oneDay(),
        next: () {
          call += 1;
          if (call == 1) return _oneDay();
          return CourierIntervals(
            shipments: [
              CourierGroup('delivery_sf', [
                CourierSlot(
                  date: '2026-12-03',
                  from: '10:00',
                  to: '17:00',
                  fitting: false,
                  partial: false,
                ),
              ]),
            ],
            combined: const [],
            express: const [],
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppText.chooseTime));
    await tester.pumpAndSettle();
    await tester.tap(find.text('09:00 - 16:00'));
    await tester.pumpAndSettle();
    expect(await form.currentState!.markMissing(), 'courier-time-delivery_sf');
    await tester.pump();
    expect(find.text(AppText.timeGone), findsOneWidget);
  });
}

CourierIntervals _oneDay() {
  return CourierIntervals(
    shipments: [
      CourierGroup('delivery_sf', [
        CourierSlot(
          date: '2026-12-03',
          from: '09:00',
          to: '16:00',
          fitting: true,
          partial: false,
        ),
      ]),
    ],
    combined: const [],
    express: const [],
  );
}

CourierIntervals _twoDays() {
  CourierSlot slot(String code, String date) {
    return CourierSlot(
      date: date,
      from: '09:00',
      to: '16:00',
      fitting: true,
      partial: true,
    );
  }

  return CourierIntervals(
    shipments: [
      CourierGroup('delivery_sf', [slot('a', '2026-12-03')]),
      CourierGroup('delivery_sf2', [slot('b', '2026-12-05')]),
    ],
    combined: [slot('c', '2026-12-05')],
    express: const [],
  );
}

Widget _form(
  GlobalKey<CourierFormState> key, {
  required CourierIntervals intervals,
  CourierIntervals Function()? next,
  List<CourierAddress>? addresses,
  Future<List<AddressHit>> Function(String query)? suggest,
  void Function(Map<String, Object?> body)? onIntervals,
}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: SingleChildScrollView(
        child: CourierForm(
          key: key,
          delivery: const CheckoutDelivery(
            name: 'Курьером',
            id: 7,
            code: 'delivery',
            price: 0,
            selected: true,
            shipments: [
              CheckoutShipment(
                code: 'delivery_sf',
                name: 'Доставка №1',
                offers: {'1': 1},
              ),
              CheckoutShipment(
                code: 'delivery_sf2',
                name: 'Доставка №2',
                offers: {'2': 1},
              ),
            ],
          ),
          items: const [
            CheckoutItem(
              productId: 1,
              name: 'топ',
              picture: '',
              quantity: 1,
              size: 'S',
              canBuy: true,
            ),
            CheckoutItem(
              productId: 2,
              name: 'юбка',
              picture: '',
              quantity: 1,
              size: 'M',
              canBuy: true,
            ),
          ],
          cityName: 'Санкт-Петербург',
          region: 'Ленинградская область',
          loadAddresses: () async =>
              addresses ??
              const [
                CourierAddress(
                  id: 1,
                  name: 'ул. Пионерская, д. 20, кв. 101',
                  city: 'Санкт-Петербург',
                  cityId: '1',
                  street: 'Пионерская',
                  streetId: '2',
                  house: '20',
                  houseId: '3',
                  apartment: '101',
                  zipcode: '190000',
                ),
              ],
          loadIntervals: (body) async {
            onIntervals?.call(body);
            return next?.call() ?? intervals;
          },
          suggest: suggest,
        ),
      ),
    ),
  );
}
