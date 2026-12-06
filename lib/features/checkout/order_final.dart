import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../web_pages.dart';

final orderFinalProvider = AsyncNotifierProvider.autoDispose
    .family<OrderFinalController, OrderFinal, String>(
      OrderFinalController.new,
      retry: (count, error) => null,
    );

class OrderFinalController extends AsyncNotifier<OrderFinal> {
  OrderFinalController(this.orderId);

  final String orderId;
  var _load = 0;

  @override
  Future<OrderFinal> build() => loadOrderFinal(ref.watch(dioProvider), orderId);

  /// After payment, or when a countdown hits zero. A failed refresh
  /// leaves the order that is already on screen.
  Future<void> reload() async {
    final load = ++_load;
    try {
      final next = await loadOrderFinal(ref.read(dioProvider), orderId);
      if (!ref.mounted || load != _load) return;
      state = AsyncData(next);
    } on Object {
      return;
    }
  }
}

Future<OrderFinal> loadOrderFinal(Dio dio, String orderId) async {
  try {
    final response = await dio.get<Object>(
      '/api/order/final/${Uri.encodeComponent(orderId)}',
    );
    final data = readOrderFinal(response.data);
    if (data.shipments.isEmpty) {
      throw const ApiException(AppText.requestFailed);
    }
    return data;
  } on DioException catch (error) {
    final parsed = error.error;
    if (parsed is ApiException) throw parsed;
    throw const ApiException(AppText.requestFailed);
  }
}

enum FinalKind { courier, omni, pickup }

class FinalPhoto {
  const FinalPhoto({required this.url, required this.quantity});

  final String url;
  final int quantity;
}

class FinalShipment {
  const FinalShipment({
    required this.id,
    required this.statusName,
    required this.payed,
    required this.cancelled,
    required this.paymentFailed,
    required this.paymentCode,
    required this.paymentText,
    required this.deadline,
    required this.paymentLink,
    required this.deliveryName,
    required this.kind,
    required this.pointName,
    required this.metro,
    required this.metroColor,
    required this.address,
    required this.workTime,
    required this.deliveryDate,
    required this.dayOfWeek,
    required this.deliveryTime,
    required this.storageDays,
    required this.porch,
    required this.floor,
    required this.withFitting,
    required this.attention,
    required this.photos,
    required this.email,
    required this.buyerName,
    required this.phone,
    required this.paymentTitle,
    required this.cardName,
    required this.goodsPrice,
    required this.discount,
    required this.deliveryPrice,
    required this.totalPrice,
    required this.loyalty,
    required this.itemCount,
    required this.buttonName,
    required this.buttonLink,
  });

  final String id;
  final String statusName;
  final bool payed;
  final bool cancelled;
  final bool paymentFailed;
  final String? paymentCode;
  final String? paymentText;
  final DateTime? deadline;
  final String? paymentLink;
  final String deliveryName;
  final FinalKind kind;
  final String? pointName;
  final String? metro;
  final String? metroColor;
  final String address;
  final String? workTime;
  final String? deliveryDate;
  final String? dayOfWeek;
  final String? deliveryTime;
  final int? storageDays;
  final String? porch;
  final String? floor;
  final bool withFitting;
  final String? attention;
  final List<FinalPhoto> photos;
  final String? email;
  final String? buyerName;
  final String? phone;
  final String paymentTitle;
  final String? cardName;
  final int goodsPrice;
  final int discount;
  final int deliveryPrice;
  final int totalPrice;
  final int? loyalty;
  final int itemCount;
  final String buttonName;
  final String buttonLink;

  bool get payable => !payed && !cancelled;

  bool get cash => paymentCode == 'cash';

  /// The pay button follows the link. The title does not.
  bool get canPay => paymentLink != null;
}

class OrderFinal {
  const OrderFinal({required this.shipments});

  final List<FinalShipment> shipments;

  /// Same rule as the site total: an unpaid non-cash shipment is waiting
  /// until its timer, then the page says the order is cancelled.
  String titleAt(DateTime now) {
    var unpaid = false;
    var expired = false;
    for (final item in shipments) {
      if (item.payed || item.cash) continue;
      final deadline = item.deadline;
      if (deadline != null && !deadline.isAfter(now)) {
        expired = true;
      } else {
        unpaid = true;
      }
    }
    if (unpaid) return AppText.orderAwaiting;
    if (expired) return AppText.orderExpired;
    return AppText.thanksOrder;
  }

  bool get paymentError =>
      shipments.any((item) => item.payable && item.paymentFailed);

  /// One order keeps the pay button under the title. Several orders
  /// each carry their own button.
  bool get singlePay => shipments.length == 1 && shipments.first.canPay;

  String? get splitNotice {
    if (shipments.length < 2) return null;
    final parcels = counted(shipments.length, 'посылку', 'посылки', 'посылок');
    return '${AppText.splitLead} $parcels — ${AppText.splitRest}';
  }

  FinalShipment? get _lead => shipments.isEmpty ? null : shipments.first;

  String? get email => _lead?.email;

  String? get buyerName => _lead?.buyerName;

  String? get phone => _lead?.phone;

  String get paymentTitle => _lead?.paymentTitle ?? '';

  String? get cardName => _lead?.cardName;

  int? get loyalty {
    var sum = 0;
    var any = false;
    for (final item in shipments) {
      final value = item.loyalty;
      if (value == null || value <= 0) continue;
      sum += value;
      any = true;
    }
    return any ? sum : null;
  }

  int get itemCount => shipments.fold(0, (sum, item) => sum + item.itemCount);

  int get goodsPrice => shipments.fold(0, (sum, item) => sum + item.goodsPrice);

  int get discount => shipments.fold(0, (sum, item) => sum + item.discount);

  int get deliveryPrice =>
      shipments.fold(0, (sum, item) => sum + item.deliveryPrice);

  int get totalPrice => shipments.fold(0, (sum, item) => sum + item.totalPrice);

  String get buttonName => _lead?.buttonName ?? '';

  String get buttonLink => _lead?.buttonLink ?? '';

  bool expired(DateTime now) {
    for (final item in shipments) {
      if (item.payed || item.cash) continue;
      final deadline = item.deadline;
      if (deadline != null && !deadline.isAfter(now)) return true;
    }
    return false;
  }
}

/// Unpaid shipments move above paid and cancelled ones.
OrderFinal readOrderFinal(Object? body) {
  final rows = body is List ? body : const [];
  final waiting = <FinalShipment>[];
  final rest = <FinalShipment>[];
  for (final row in rows) {
    final map = _map(row);
    if (map == null) continue;
    final shipment = _shipment(map);
    if (!shipment.payed) {
      waiting.add(shipment);
    } else {
      rest.add(shipment);
    }
  }
  return OrderFinal(shipments: [...waiting, ...rest]);
}

class ShipmentLine {
  const ShipmentLine(this.text, {this.timer, this.muted = false});

  final String text;
  final String? timer;
  final bool muted;
}

/// Paid orders say so. Everyone else shows `paymentText`, with the
/// countdown in a separate span while `timer` is still ahead.
ShipmentLine? shipmentLine(FinalShipment shipment, DateTime now) {
  if (shipment.payed) return const ShipmentLine(AppText.orderPaid, muted: true);
  if (shipment.cash) return null;
  final text = shipment.paymentText;
  if (text == null || text.isEmpty) return null;
  final deadline = shipment.deadline;
  if (deadline == null || !deadline.isAfter(now)) return ShipmentLine(text);
  return ShipmentLine(text, timer: timeLeft(deadline, now));
}

String timeLeft(DateTime deadline, DateTime now) {
  var left = deadline.difference(now);
  if (left.isNegative) left = Duration.zero;
  final minutes = left.inMinutes.toString().padLeft(2, '0');
  final seconds = left.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String? scheduleLine(FinalShipment shipment, DateTime now) {
  return switch (shipment.kind) {
    FinalKind.courier => _courierWhen(shipment, now),
    FinalKind.omni => _omniWhen(shipment, now),
    FinalKind.pickup => _pickupWhen(shipment, now),
  };
}

String? entranceLine(FinalShipment shipment) {
  if (shipment.kind != FinalKind.courier) return null;
  final parts = <String>[];
  final porch = shipment.porch;
  final floor = shipment.floor;
  if (porch != null) {
    parts.add(
      porch.contains(AppText.porchWord) ? porch : '$porch ${AppText.porchWord}',
    );
  }
  if (floor != null) {
    parts.add(
      floor.contains(AppText.floorWord) ? floor : '$floor ${AppText.floorWord}',
    );
  }
  if (parts.isEmpty) return null;
  final line = parts.join(', ');
  return line.endsWith('.') ? line : '$line.';
}

String bonusLabel(int value) {
  final spaced = formatRubles(value).replaceAll(' ₽', '');
  final word = counted(value, 'бонус', 'бонуса', 'бонусов');
  return '$spaced ${word.substring(word.indexOf(' ') + 1)}';
}

String formatOrderPhone(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  final local = digits.length == 11 && digits.startsWith('8')
      ? '7${digits.substring(1)}'
      : digits;
  if (local.length != 11 || !local.startsWith('7')) return raw;
  return '+7 ${local.substring(1, 4)} ${local.substring(4, 7)}-${local.substring(7, 9)}-${local.substring(9)}';
}

FinalShipment _shipment(Map<String, Object?> row) {
  final order = _map(row['order']) ?? const {};
  final buyer = _map(order['buyerData']) ?? const {};
  final delivery = _map(order['deliveryInfo']) ?? const {};
  final payment = _map(order['paymentInfo']) ?? const {};
  final button = _map(row['button']) ?? const {};
  final statusName =
      _text(order['statusName']) ?? _text(row['statusName']) ?? '';
  final name = _text(delivery['name']) ?? _text(order['deliveryName']) ?? '';
  final code = _text(order['deliveryCode']);
  final kind = _kind(code, name);
  final point = _text(delivery['deliveryTypeName']);
  return FinalShipment(
    id: _text(order['id']) ?? _text(order['accountNumber']) ?? '',
    statusName: statusName,
    payed: order['payed'] == true,
    cancelled: statusName.toLowerCase().contains('отмен'),
    paymentFailed: _failed(payment),
    paymentCode: _text(order['paymentCode']),
    paymentText: _text(row['paymentText']),
    deadline: _deadline(order['timer']) ?? _deadline(row['timer']),
    paymentLink: _link(row['paymentLink']) ?? _link(order['paymentLink']),
    deliveryName: name,
    kind: kind,
    pointName: kind == FinalKind.omni && point != null && point != name
        ? point
        : null,
    metro: kind == FinalKind.courier ? null : _text(delivery['metro']),
    metroColor: _text(delivery['metroColor']),
    address: _text(delivery['address']) ?? _text(order['address']) ?? '',
    workTime: _text(delivery['workTime']),
    deliveryDate:
        _text(delivery['deliveryDate']) ??
        _text(delivery['estimatedDeliveryDate']) ??
        _text(buyer['DELIVERY_DATE']),
    dayOfWeek: _text(delivery['deliveryDayOfWeek']),
    deliveryTime: _time(delivery, buyer),
    storageDays: kind == FinalKind.pickup ? _int(buyer['STORAGE_DAYS']) : null,
    porch: _text(buyer['DELIVERY_ADDRESS_PORCH']),
    floor: _text(buyer['DELIVERY_ADDRESS_FLOOR']),
    withFitting: delivery['withFitting'] == true,
    attention:
        _text(delivery['conditions']) ??
        _text(delivery['deliveryNote']) ??
        _text(delivery['description']),
    photos: _photos(order['items']),
    email: _text(buyer['EMAIL']),
    buyerName: _person(buyer),
    phone: _text(buyer['PHONE']),
    paymentTitle: _text(payment['title']) ?? _text(order['paymentName']) ?? '',
    cardName: _card(payment['card']),
    goodsPrice: _int(order['price']) ?? 0,
    discount: _int(order['discountPrice']) ?? 0,
    deliveryPrice: _int(order['deliveryPrice']) ?? 0,
    totalPrice: _int(order['totalPrice']) ?? 0,
    loyalty: _loyalty(row['additionalInfo']),
    itemCount: _count(order['items']),
    buttonName: _text(button['name']) ?? '',
    buttonLink: _text(button['link']) ?? '',
  );
}

FinalKind _kind(String? code, String name) {
  final value = (code ?? '').toLowerCase();
  final title = name.toLowerCase();
  if (value == 'omni' || value == 'omni2' || title.contains('магазин')) {
    return FinalKind.omni;
  }
  if (value == 'delivery' ||
      value == 'courier' ||
      value == 'post' ||
      title.contains('курьер')) {
    return FinalKind.courier;
  }
  return FinalKind.pickup;
}

bool _failed(Map<String, Object?> payment) {
  if (payment['error'] == true) return true;
  final status = (_text(payment['status']) ?? '').toLowerCase();
  return status.contains('сбой') || status.contains('отклон');
}

String? _courierWhen(FinalShipment shipment, DateTime now) {
  final date = _dated(shipment.deliveryDate, now, withDay: true);
  final parts = <String>[?date, ?shipment.dayOfWeek, ?shipment.deliveryTime];
  if (parts.isEmpty) return null;
  return parts.join(', ');
}

String? _omniWhen(FinalShipment shipment, DateTime now) {
  final date = _dated(shipment.deliveryDate, now, withDay: false);
  final parts = <String>[
    ?date,
    if (shipment.withFitting) AppText.withFittingShort,
  ];
  if (parts.isEmpty) return null;
  return '${AppText.deliveryDateLabel}${parts.join(', ')}';
}

String? _pickupWhen(FinalShipment shipment, DateTime now) {
  final date = _calendar(shipment.deliveryDate);
  final parts = <String>[?date, ?shipment.dayOfWeek];
  final days = shipment.storageDays;
  if (days != null) {
    parts.add('срок хранения: ${counted(days, 'день', 'дня', 'дней')}');
  }
  if (parts.isEmpty) return null;
  return '${AppText.deliveryOn}${parts.join(', ')}';
}

/// Courier leads with Сегодня/Завтра. Omni uses the short word only.
String? _dated(String? raw, DateTime now, {required bool withDay}) {
  final calendar = _calendar(raw);
  if (calendar == null) return null;
  final parsed = _day(raw);
  if (parsed == null) return calendar;
  final today = DateTime(now.year, now.month, now.day);
  if (parsed == today) {
    return withDay
        ? '${AppText.today}, $calendar'
        : AppText.today.toLowerCase();
  }
  if (parsed == today.add(const Duration(days: 1))) {
    return withDay
        ? '${AppText.tomorrow}, $calendar'
        : AppText.tomorrow.toLowerCase();
  }
  return calendar;
}

String? _calendar(String? raw) {
  final parsed = _day(raw);
  if (parsed == null) return raw;
  return '${parsed.day} ${_months[parsed.month - 1]}';
}

DateTime? _day(String? raw) {
  if (raw == null) return null;
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return null;
  return DateTime(parsed.year, parsed.month, parsed.day);
}

const _months = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];

String? _time(Map<String, Object?> delivery, Map<String, Object?> buyer) {
  final ready = _text(delivery['deliveryTime']);
  if (ready != null) return ready;
  final from = _text(buyer['DELIVERY_INTERVAL_FROM']);
  final to = _text(buyer['DELIVERY_INTERVAL_TO']);
  if (from == null || to == null) return null;
  return '$from – $to';
}

String? _person(Map<String, Object?> buyer) {
  final parts = <String>[
    if (_text(buyer['FIRST_NAME']) != null) _text(buyer['FIRST_NAME'])!,
    if (_text(buyer['LAST_NAME']) != null) _text(buyer['LAST_NAME'])!,
  ];
  if (parts.isEmpty) return null;
  return parts.join(' ');
}

String? _card(Object? value) {
  final card = _map(value);
  if (card == null) return null;
  return _text(card['cardName']);
}

int? _loyalty(Object? value) {
  final map = _map(value);
  if (map != null) return _int(map['loyaltyToAdd']);
  if (value is! List) return null;
  var sum = 0;
  var any = false;
  for (final item in value) {
    final part = _loyalty(item);
    if (part == null) continue;
    sum += part;
    any = true;
  }
  return any ? sum : null;
}

List<FinalPhoto> _photos(Object? value) {
  if (value is! List) return const [];
  final order = <String>[];
  final counts = <String, int>{};
  final urls = <String, String>{};
  for (final item in value) {
    final map = _map(item);
    if (map == null) continue;
    final url = _text(map['pictureUrl']) ?? '';
    final key = url.isEmpty ? 'id:${_text(map['id'])}' : url;
    if (!counts.containsKey(key)) order.add(key);
    counts[key] = (counts[key] ?? 0) + (_int(map['quantity']) ?? 1);
    urls[key] = url;
  }
  return [
    for (final key in order)
      FinalPhoto(url: urls[key] ?? '', quantity: counts[key] ?? 1),
  ];
}

int _count(Object? value) {
  if (value is! List) return 0;
  var sum = 0;
  for (final item in value) {
    final map = _map(item);
    if (map == null) continue;
    sum += _int(map['quantity']) ?? 1;
  }
  return sum;
}

DateTime? _deadline(Object? value) {
  final text = _text(value);
  if (text == null) return null;
  final parsed = int.tryParse(text);
  if (parsed == null) return null;
  final millis = parsed > 100000000000 ? parsed : parsed * 1000;
  return DateTime.fromMillisecondsSinceEpoch(millis);
}

String? _link(Object? value) {
  final text = _text(value);
  if (text == null || text.isEmpty) return null;
  return text;
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value);
  return null;
}

String? _text(Object? value) {
  if (value == null) return null;
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  if (value is num || value is bool) return value.toString();
  return null;
}

Map<String, Object?>? _map(Object? value) {
  if (value is! Map) return null;
  return value.map((key, item) => MapEntry(key.toString(), item));
}
