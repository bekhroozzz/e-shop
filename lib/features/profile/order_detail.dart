import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../web_pages.dart';
import 'orders.dart';

final orderDetailProvider = AsyncNotifierProvider.autoDispose
    .family<OrderDetailController, OrderDetail, String>(
      OrderDetailController.new,
      retry: (count, error) => null,
    );

class OrderDetailController extends AsyncNotifier<OrderDetail> {
  OrderDetailController(this.id);

  final String id;
  var _load = 0;

  @override
  Future<OrderDetail> build() => loadOrderDetail(ref.watch(dioProvider), id);

  /// After a payment, cancel, prolong, or pull-down. A failed refresh
  /// leaves the order that is already on screen.
  Future<void> reload() async {
    final load = ++_load;
    try {
      final next = await loadOrderDetail(ref.read(dioProvider), id);
      if (!ref.mounted || load != _load) return;
      state = AsyncData(next);
    } on Object {
      return;
    }
  }
}

/// Same rule as the site: a whole-number `orderId` query wins over the path.
String orderLookupId(String id, String? orderId) {
  return orderId != null && int.tryParse(orderId)?.toString() == orderId
      ? orderId
      : id;
}

Future<OrderDetail> loadOrderDetail(Dio dio, String id) async {
  try {
    final response = await dio.get<Object>(
      '/api/account/order-info/${Uri.encodeComponent(id)}',
    );
    return readOrderDetail(response.data);
  } on DioException catch (error) {
    throw apiFailure(error);
  }
}

/// The SBP payload is the whole body, a non-empty string.
String readPayload(Object? data) {
  if (data is String && data.isNotEmpty) return data;
  throw const ApiException(AppText.requestFailed);
}

Future<String> paymentPayload(Dio dio, int id) async {
  try {
    final response = await dio.post<Object>('/api/payment/$id');
    return readPayload(response.data);
  } on DioException catch (error) {
    throw apiFailure(error);
  }
}

Future<List<SbpBank>> loadBanks(
  Dio dio,
  String platform,
  String payload,
) async {
  try {
    final response = await dio.get<Object>(
      '/sbp-members/',
      queryParameters: {'platform': platform, 'payload': payload},
    );
    return readBanks(response.data);
  } on DioException catch (error) {
    throw apiFailure(error);
  }
}

List<SbpBank> readBanks(Object? data) {
  final members = data is Map ? data['members'] : null;
  if (members is! List) return const [];
  return [
    for (final item in members)
      if (item is Map &&
          _text(item['name']) != null &&
          _text(item['url']) != null)
        SbpBank(
          name: _text(item['name'])!,
          logo: _text(item['logo']),
          url: _text(item['url'])!,
        ),
  ];
}

Future<void> cancelOrder(Dio dio, int id, String reason) =>
    _post(dio, '/api/order/cancel/$id', {'reason': reason});

Future<void> repeatOrder(Dio dio, int id) =>
    _post(dio, '/api/order/repeat/$id', {'confirm': true});

Future<void> prolongOrder(Dio dio, int id) =>
    _post(dio, '/api/order/prolong/$id', null);

Future<void> _post(Dio dio, String path, Object? body) async {
  try {
    await dio.post<Object>(path, data: body);
  } on DioException catch (error) {
    throw apiFailure(error);
  }
}

class SbpBank {
  const SbpBank({required this.name, required this.logo, required this.url});

  final String name;
  final String? logo;
  final String url;
}

class OrderDetail {
  const OrderDetail({required this.shipments, required this.giftCard});

  /// Unpaid shipments first.
  final List<Shipment> shipments;
  final bool giftCard;
}

class Receipt {
  const Receipt({this.id, this.title, this.link});

  final int? id;
  final String? title;
  final String? link;
}

class Checkpoint {
  const Checkpoint({this.name, this.date});

  final String? name;
  final String? date;
}

class DetailItem {
  const DetailItem({
    this.id,
    this.name = '',
    this.url,
    this.pictureUrl,
    this.article,
    this.color,
    this.size,
    this.price = 0,
    this.basePrice = 0,
    this.quantity = 0,
    this.status,
    this.outOfStock = false,
    this.unBought = false,
    this.claimed = false,
  });

  final int? id;
  final String name;
  final String? url;
  final String? pictureUrl;
  final String? article;
  final String? color;
  final String? size;
  final int price;
  final int basePrice;
  final int quantity;
  final String? status;
  final bool outOfStock;
  final bool unBought;
  final bool claimed;

  bool get faded => outOfStock || unBought || fadedStatus(status);

  bool get refund {
    final value = status?.toLowerCase();
    return value == 'возврат' || value == 'не выкуплен';
  }

  bool get showBasePrice => basePrice > price && !refund && !claimed;

  bool get noStock => outOfStock || status?.toLowerCase() == 'нет в наличии';
}

class Shipment {
  const Shipment({
    this.id = 0,
    this.accountNumber,
    this.online = false,
    this.payed = false,
    this.paymentCode,
    this.paymentLink,
    this.deadline,
    this.canCancel = false,
    this.canRepeat = false,
    this.canProlong = false,
    this.trackingLink,
    this.deliveryCode,
    this.deliveryName,
    this.deliveryTypeName,
    this.metro,
    this.metroColor,
    this.description,
    this.address,
    this.workTime,
    this.conditions,
    this.routeDescription,
    this.storeDays,
    this.withFitting = false,
    this.deliveryDate,
    this.deliveryDayOfWeek,
    this.deliveryTime,
    this.latitude,
    this.longitude,
    this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.shippingMethod,
    this.porch,
    this.floor,
    this.paymentTitle,
    this.paymentStatus,
    this.paymentError = false,
    this.cardSystem,
    this.cardName,
    this.receipts = const [],
    this.giftEmail,
    this.giftFio,
    this.giftPhone,
    this.giftDate,
    this.giftCardPayedAmount = 0,
    this.price = 0,
    this.discountPrice = 0,
    this.deliveryPrice = 0,
    this.totalPrice = 0,
    this.items = const [],
    this.checkpoints = const [],
    this.currentCheckpoint = -1,
    this.notifications = const [],
  });

  final int id;
  final String? accountNumber;
  final bool online;
  final bool payed;
  final String? paymentCode;
  final String? paymentLink;
  final DateTime? deadline;
  final bool canCancel;
  final bool canRepeat;
  final bool canProlong;
  final String? trackingLink;
  final String? deliveryCode;
  final String? deliveryName;
  final String? deliveryTypeName;
  final String? metro;
  final String? metroColor;
  final String? description;
  final String? address;
  final String? workTime;
  final String? conditions;
  final String? routeDescription;
  final String? storeDays;
  final bool withFitting;
  final String? deliveryDate;
  final String? deliveryDayOfWeek;
  final String? deliveryTime;
  final double? latitude;
  final double? longitude;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? shippingMethod;
  final String? porch;
  final String? floor;
  final String? paymentTitle;
  final String? paymentStatus;
  final bool paymentError;
  final String? cardSystem;
  final String? cardName;
  final List<Receipt> receipts;
  final String? giftEmail;
  final String? giftFio;
  final String? giftPhone;
  final String? giftDate;
  final int giftCardPayedAmount;
  final int price;
  final int discountPrice;
  final int deliveryPrice;
  final int totalPrice;
  final List<DetailItem> items;
  final List<Checkpoint> checkpoints;
  final int currentCheckpoint;
  final List<String> notifications;

  /// A link, not paid, and the timer is not out.
  bool canPay(DateTime now) {
    final end = deadline;
    return paymentLink != null && !payed && (end == null || end.isAfter(now));
  }

  bool waiting(DateTime now) => canPay(now) && paymentCode != 'cash';

  /// The page needs a clock only while this is true.
  bool ticking(DateTime now) => canPay(now) && deadline != null;

  String? get mapLink {
    final lat = latitude;
    final lon = longitude;
    return lat == null || lon == null ? null : 'https://2gis.ru/geo/$lon,$lat';
  }
}

class OrderTotals {
  const OrderTotals({
    this.discount = 0,
    this.price = 0,
    this.delivery = 0,
    this.total = 0,
    this.giftCardPayed = 0,
    this.quantity = 0,
  });

  final int discount;
  final int price;
  final int delivery;
  final int total;
  final int giftCardPayed;
  final int quantity;
}

OrderTotals totalsOf(List<Shipment> shipments) {
  var discount = 0, price = 0, delivery = 0, total = 0, gift = 0, quantity = 0;
  for (final s in shipments) {
    discount += s.discountPrice;
    price += s.price;
    delivery += s.deliveryPrice;
    total += s.totalPrice;
    gift += s.giftCardPayedAmount;
    for (final item in s.items) {
      quantity += item.quantity;
    }
  }
  return OrderTotals(
    discount: discount,
    price: price,
    delivery: delivery,
    total: total,
    giftCardPayed: gift,
    quantity: quantity,
  );
}

OrderDetail readOrderDetail(Object? data) {
  if (data is! List || data.isEmpty) {
    throw const ApiException(AppText.requestFailed);
  }
  // The site reads ordersData[0] before it sorts unpaid orders up.
  final giftCard = _m(_m(data.first)['giftCardData']).isNotEmpty;
  final all = [
    for (final row in data)
      if (row is Map) _shipment(row),
  ];
  if (all.isEmpty) throw const ApiException(AppText.requestFailed);
  // Dart sort is not stable, so two lists keep the API order inside a group.
  return OrderDetail(
    shipments: [...all.where((s) => !s.payed), ...all.where((s) => s.payed)],
    giftCard: giftCard,
  );
}

/// `Доставим: 04 декабря 2026, пт., 10:00 – 14:00`. Hidden for `omni`.
String? deliveryWhen(Shipment s) {
  final raw = s.deliveryDate;
  if (raw == null || s.shippingMethod == 'omni') return null;
  final parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  final date = parsed == null
      ? raw
      : '${parsed.day.toString().padLeft(2, '0')} '
            '${ruMonths[parsed.month - 1]} ${parsed.year}';
  final day = s.deliveryDayOfWeek;
  final time = s.deliveryTime;
  return '${AppText.deliverBy}$date'
      '${day == null ? '' : ', $day'}'
      '${time == null ? '' : '., $time'}';
}

String deliveryHeading(Shipment s) {
  if (!s.online) return AppText.orderStore;
  final name = s.deliveryName ?? '';
  if (s.deliveryCode != 'delivery_sf' && s.deliveryCode != 'delivery_sfs') {
    return name;
  }
  final fitting = s.withFitting ? AppText.withFittingShort : AppText.noFitting;
  return '$name $fitting'.trim();
}

String? addressLine(Shipment s) {
  final address = s.address;
  if (address == null) return null;
  final porch = s.porch == null ? '' : ', ${s.porch} ${AppText.porchWord}';
  final floor = s.floor == null ? '' : ', ${s.floor} ${AppText.floorWord}';
  return '$address$porch$floor';
}

/// `removeAddressFromRouteDescripPvzModal` from the site, after tags go.
String routeHint(String raw) {
  var text = plain(raw);
  final colon = RegExp(r'^[^:]*:\s*');
  if (colon.hasMatch(text)) {
    text = text.replaceFirst(colon, '').trim();
  } else if (text.toLowerCase().startsWith('г.')) {
    text = text
        .replaceFirst(
          RegExp(r'^г\..+?\.\s+(?:\S.*?|\s)\.\s*', caseSensitive: false),
          '',
        )
        .trim();
  } else {
    text = text.replaceFirst(RegExp(r'^.+?\.\s*'), '').trim();
  }
  if (text.isEmpty) return text;
  text = text[0].toUpperCase() + text.substring(1);
  return text.replaceAllMapped(
    RegExp(r'(\.)(\s*)([a-zа-я])', caseSensitive: false),
    (match) => '. ${match[3]!.toUpperCase()}',
  );
}

/// Tags out, the few entities the API sends decoded.
String plain(String html) {
  return html
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&')
      .trim();
}

/// Minutes and seconds. Not shared with the order final screen on purpose.
String timeLeft(DateTime deadline, DateTime now) {
  var left = deadline.difference(now);
  if (left.isNegative) left = Duration.zero;
  final minutes = left.inMinutes.toString().padLeft(2, '0');
  final seconds = left.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// `/product/{code}` inside a site link, or null.
String? productRoute(String? url) {
  final code = url == null
      ? null
      : RegExp(r'/product/([^/?#]+)').firstMatch(url)?.group(1);
  return code == null ? null : '/product/$code';
}

Shipment _shipment(Map<dynamic, dynamic> j) {
  final info = _m(j['deliveryInfo']);
  final pickup = _m(info['pickupInfo']);
  final buyer = _m(j['buyerData']);
  final payment = _m(j['paymentInfo']);
  final card = _m(payment['card']);
  final gift = _m(j['giftCardData']);
  final progress = _m(j['statusProgress']);
  return Shipment(
    id: readInt(j['id']) ?? 0,
    accountNumber: _text(j['accountNumber']),
    online: j['online'] == true,
    payed: j['payed'] == true,
    paymentCode: _text(j['paymentCode']),
    paymentLink: _text(j['paymentLink']),
    deadline: _deadline(j['timer']),
    canCancel: j['canCancel'] == true,
    canRepeat: j['canRepeat'] == true,
    canProlong: j['canProlong'] == true,
    trackingLink: _text(j['trackingLink']),
    deliveryCode: _text(j['deliveryCode']),
    deliveryName: _text(info['name']),
    deliveryTypeName: _text(info['deliveryTypeName']),
    metro: _text(info['metro']),
    metroColor: _text(info['metroColor']),
    description: _text(info['description']),
    address: _text(info['address']),
    workTime: _text(info['workTime']),
    conditions: _text(info['conditions']),
    routeDescription: _text(info['routeDescription']),
    storeDays: _text(info['storeDays']),
    withFitting: info['withFitting'] == true,
    deliveryDate: _text(info['deliveryDate']),
    deliveryDayOfWeek: _text(info['deliveryDayOfWeek']),
    deliveryTime: _text(info['deliveryTime']),
    latitude: _coordinate(pickup['latitude']),
    longitude: _coordinate(pickup['longitude']),
    email: _text(buyer['EMAIL']),
    firstName: _text(buyer['FIRST_NAME']),
    lastName: _text(buyer['LAST_NAME']),
    phone: _text(buyer['PHONE']),
    shippingMethod: _text(buyer['SHIPPING_METHOD_CODE']),
    porch: _text(buyer['DELIVERY_ADDRESS_PORCH']),
    floor: _text(buyer['DELIVERY_ADDRESS_FLOOR']),
    paymentTitle: _text(payment['title']),
    paymentStatus: _text(payment['status']),
    paymentError: payment['error'] == true,
    cardSystem: _text(card['systemName']),
    cardName: _text(card['cardName']),
    receipts: [
      for (final r in _list(j['receipts']))
        if (r is Map)
          Receipt(
            id: readInt(r['id']),
            title: _text(r['title']),
            link: _text(r['link']),
          ),
    ],
    giftEmail: _text(gift['recipientEmail']),
    giftFio: _text(gift['recipientFio']),
    giftPhone: _text(gift['recipientPhone']),
    giftDate: _text(gift['dateSend']),
    giftCardPayedAmount: readInt(j['giftCardPayedAmount']) ?? 0,
    price: readInt(j['price']) ?? 0,
    discountPrice: readInt(j['discountPrice']) ?? 0,
    deliveryPrice: readInt(j['deliveryPrice']) ?? 0,
    totalPrice: readInt(j['totalPrice']) ?? 0,
    items: [
      for (final i in _list(j['items']))
        if (i is Map)
          DetailItem(
            id: readInt(i['id']),
            name: _text(i['name']) ?? '',
            url: _text(i['url']),
            pictureUrl: _text(i['pictureUrl']),
            article: _text(i['article']),
            color: _text(i['color']),
            size: _text(i['size']),
            price: readInt(i['price']) ?? 0,
            basePrice: readInt(i['basePrice']) ?? 0,
            quantity: readInt(i['quantity']) ?? 0,
            status: _text(i['status']),
            outOfStock: i['outOfStock'] == true,
            unBought: i['unBought'] == true,
            claimed: i['claimed'] == true,
          ),
    ],
    checkpoints: [
      for (final c in _list(progress['checkpoints']))
        if (c is Map)
          Checkpoint(name: _text(c['name']), date: _text(c['date'])),
    ],
    currentCheckpoint: readInt(progress['currentCheckpointIndex']) ?? -1,
    notifications: [
      for (final n in _list(progress['notifications']))
        if (n is String && n.trim().isNotEmpty) n,
    ],
  );
}

/// Seconds below 1e11, milliseconds above. Same rule as the order final page.
DateTime? _deadline(Object? value) {
  final number = readInt(value);
  if (number == null || number <= 0) return null;
  return DateTime.fromMillisecondsSinceEpoch(
    number < 100000000000 ? number * 1000 : number,
  );
}

double? _coordinate(Object? value) {
  if (value is num) return value.toDouble();
  return value is String ? double.tryParse(value) : null;
}

Map<dynamic, dynamic> _m(Object? value) => value is Map ? value : const {};

List<dynamic> _list(Object? value) => value is List ? value : const [];

String? _text(Object? value) {
  if (value is num) return value.toString();
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
