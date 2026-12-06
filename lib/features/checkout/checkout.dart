import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../web_pages.dart';
import 'pickup_points.dart';

/// One recalculation of `POST /api/cart`. The generated client is not used:
/// `shipments[].availableOffers` is a product-id map in the live body, and the
/// spec types it as a list of integers.
class CheckoutData {
  const CheckoutData({
    required this.cityName,
    required this.items,
    required this.unavailable,
    required this.deliveries,
    required this.payments,
    required this.user,
    required this.deliveryPrice,
    required this.totalBasePrice,
    required this.totalPrice,
    required this.totalDiscount,
    required this.totalProducts,
    required this.loyaltyToAdd,
    this.promoCode,
    this.promoError,
    this.cityKladr,
  });

  final String cityName;

  /// Kladr of the checkout city. DaData filters streets with it.
  final String? cityKladr;
  final List<CheckoutItem> items;
  final List<CheckoutItem> unavailable;
  final List<CheckoutDelivery> deliveries;
  final List<CheckoutPayment> payments;
  final CheckoutUser user;
  final int deliveryPrice;
  final int totalBasePrice;
  final int totalPrice;
  final int totalDiscount;
  final int totalProducts;
  final int loyaltyToAdd;
  final String? promoCode;
  final String? promoError;

  bool get isEmpty => items.isEmpty && unavailable.isEmpty;

  CheckoutData withUser(CheckoutUser user) {
    return CheckoutData(
      cityName: cityName,
      items: items,
      unavailable: unavailable,
      deliveries: deliveries,
      payments: payments,
      user: user,
      deliveryPrice: deliveryPrice,
      totalBasePrice: totalBasePrice,
      totalPrice: totalPrice,
      totalDiscount: totalDiscount,
      totalProducts: totalProducts,
      loyaltyToAdd: loyaltyToAdd,
      promoCode: promoCode,
      promoError: promoError,
      cityKladr: cityKladr,
    );
  }

  CheckoutDelivery? get selectedDelivery {
    for (final delivery in deliveries) {
      if (delivery.selected) return delivery;
    }
    if (deliveries.isEmpty) return null;
    return deliveries.first;
  }

  CheckoutPayment? get selectedPayment {
    for (final payment in payments) {
      if (payment.selected) return payment;
    }
    return null;
  }
}

class CheckoutItem {
  const CheckoutItem({
    required this.productId,
    required this.name,
    required this.picture,
    required this.quantity,
    required this.size,
    required this.canBuy,
  });

  final int productId;
  final String name;
  final String picture;
  final int quantity;
  final String size;
  final bool canBuy;

  CheckoutItem withQuantity(int quantity) {
    return CheckoutItem(
      productId: productId,
      name: name,
      picture: picture,
      quantity: quantity,
      size: size,
      canBuy: canBuy,
    );
  }
}

class CheckoutDelivery {
  const CheckoutDelivery({
    required this.name,
    required this.id,
    required this.code,
    required this.price,
    required this.selected,
    required this.shipments,
    this.term,
    this.dateFrom,
    this.dateTo,
    this.payAttention,
  });

  final String name;
  final int id;
  final String code;
  final int price;
  final bool selected;
  final List<CheckoutShipment> shipments;
  final String? term;
  final String? dateFrom;
  final String? dateTo;
  final String? payAttention;
}

class CheckoutShipment {
  const CheckoutShipment({
    required this.code,
    required this.name,
    required this.offers,
  });

  final String code;
  final String name;

  /// Product id to quantity. Empty means the shipment did not name products.
  final Map<String, int> offers;
}

class CheckoutPayment {
  const CheckoutPayment({
    required this.code,
    required this.name,
    required this.description,
    required this.selected,
    required this.active,
    this.id,
    this.shortLabel,
    this.cardId,
    this.cardName,
    this.inactiveReason,
  });

  final int? id;
  final String code;
  final String name;
  final String description;
  final bool selected;
  final bool active;
  final String? shortLabel;
  final String? cardId;
  final String? cardName;
  final String? inactiveReason;

  /// Saved card and "new card" share `sber`. The card id keeps them apart.
  String get key => '$code|${cardId ?? ''}';
}

class CheckoutUser {
  const CheckoutUser({
    required this.name,
    required this.email,
    required this.phone,
    required this.mailing,
  });

  final String name;
  final String email;
  final String phone;
  final bool mailing;
}

class CheckoutDraft {
  const CheckoutDraft({
    this.deliveryCode,
    this.paymentCode,
    this.cardId,
    this.promoCode = '',
    this.points = const {},
    this.warehouses = const {},
    this.saveCard = false,
  });

  final String? deliveryCode;
  final String? paymentCode;
  final String? cardId;
  final String promoCode;
  final Map<String, String> points;

  /// `shipmentCode` → `dispatchWarehouse` of the chosen point.
  final Map<String, String> warehouses;

  /// `saveCard` on `POST /api/order`. The cart body has no field for it.
  final bool saveCard;

  CheckoutDraft copy({
    String? deliveryCode,
    String? paymentCode,
    String? cardId,
    bool keepCard = true,
    String? promoCode,
    Map<String, String>? points,
    Map<String, String>? warehouses,
    bool? saveCard,
  }) {
    return CheckoutDraft(
      deliveryCode: deliveryCode ?? this.deliveryCode,
      paymentCode: paymentCode ?? this.paymentCode,
      cardId: keepCard ? (cardId ?? this.cardId) : cardId,
      promoCode: promoCode ?? this.promoCode,
      points: points ?? this.points,
      warehouses: warehouses ?? this.warehouses,
      saveCard: saveCard ?? this.saveCard,
    );
  }
}

class SavedPoint {
  const SavedPoint({
    required this.id,
    required this.shipmentCode,
    required this.deliveryCode,
    required this.title,
    required this.address,
    this.metro,
    this.metroColor,
    this.hours,
    this.note,
    this.deliveryLine,
    this.rules,
    this.payments,
    this.availableIds = const [],
    this.dispatchWarehouse,
    this.attention,
  });

  final String id;
  final String shipmentCode;
  final String deliveryCode;
  final String title;
  final String address;
  final String? metro;
  final String? metroColor;
  final String? hours;
  final String? note;

  /// `Доставка: 06 декабря, вс, срок хранения: 7 дней` from the point detail.
  final String? deliveryLine;

  /// `additionalInfo.deliveryRules` from the point detail.
  final String? rules;

  /// `additionalInfo.payments` from the point detail.
  final String? payments;

  /// Product ids this store can hand over. Empty for a pickup point.
  final List<String> availableIds;

  /// From the point detail. The cart shipment is ignored without it.
  final String? dispatchWarehouse;

  /// `payAttentionText` from the point detail.
  final String? attention;

  Map<String, Object?> toJson() => {
    'id': id,
    'shipmentCode': shipmentCode,
    'deliveryCode': deliveryCode,
    'title': title,
    'address': address,
    'metro': metro,
    'metroColor': metroColor,
    'hours': hours,
    'note': note,
    'deliveryLine': deliveryLine,
    'rules': rules,
    'payments': payments,
    'availableIds': availableIds,
    'dispatchWarehouse': dispatchWarehouse,
    'attention': attention,
  };

  static SavedPoint? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final shipment = json['shipmentCode'];
    final delivery = json['deliveryCode'];
    if (id is! String || shipment is! String || delivery is! String) {
      return null;
    }
    if (id.isEmpty || shipment.isEmpty || delivery.isEmpty) return null;
    return SavedPoint(
      id: id,
      shipmentCode: shipment,
      deliveryCode: delivery,
      title: json['title'] is String ? json['title'] as String : '',
      address: json['address'] is String ? json['address'] as String : '',
      metro: json['metro'] is String ? json['metro'] as String : null,
      metroColor: json['metroColor'] is String
          ? json['metroColor'] as String
          : null,
      hours: json['hours'] is String ? json['hours'] as String : null,
      note: json['note'] is String ? json['note'] as String : null,
      deliveryLine: json['deliveryLine'] is String
          ? json['deliveryLine'] as String
          : null,
      rules: json['rules'] is String ? json['rules'] as String : null,
      payments: json['payments'] is String ? json['payments'] as String : null,
      availableIds: [
        if (json['availableIds'] is List)
          for (final id in json['availableIds'] as List)
            if (id is String) id,
      ],
      dispatchWarehouse: json['dispatchWarehouse'] is String
          ? json['dispatchWarehouse'] as String
          : null,
      attention: json['attention'] is String
          ? json['attention'] as String
          : null,
    );
  }
}

SavedPoint pointWithDetail(SavedPoint point, PickupDetail detail) {
  return SavedPoint(
    id: point.id,
    shipmentCode: point.shipmentCode,
    deliveryCode: point.deliveryCode,
    title: detail.name ?? point.title,
    address: detail.address ?? point.address,
    metro: detail.metro ?? point.metro,
    metroColor: point.metroColor,
    hours: detail.hours ?? point.hours,
    note: point.note,
    deliveryLine:
        pickupDeliveryLine(detail.dateFrom, detail.dateTo, detail.storeDays) ??
        point.deliveryLine,
    rules: detail.rules ?? point.rules,
    payments: detail.payments ?? point.payments,
    availableIds: point.availableIds,
    dispatchWarehouse: detail.warehouse ?? point.dispatchWarehouse,
    attention: detail.attention ?? point.attention,
  );
}

const _weekdays = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'];

/// `Доставка: 06 декабря, вс, срок хранения: 7 дней`.
String? pickupDeliveryLine(String? from, String? to, String? storeDays) {
  final start = _dated(from);
  final end = _dated(to);
  final String? when;
  if (start == null) {
    when = null;
  } else if (end == null || start == end) {
    when = start;
  } else {
    when = '$start – $end';
  }
  final days = storeDays?.trim();
  final storage = days == null || days.isEmpty ? null : days;
  if (when == null && storage == null) return null;
  if (when == null) return '${AppText.storageLead}$storage';
  if (storage == null) return '${AppText.deliveryLead}$when';
  return '${AppText.deliveryLead}$when, ${AppText.storageLead}$storage';
}

/// `06 декабря, вс` from `2026-12-06`.
String? _dated(String? raw) {
  if (raw == null || raw.length < 10) return null;
  final parts = raw.substring(0, 10).split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null ||
      month == null ||
      day == null ||
      month < 1 ||
      month > 12 ||
      day < 1 ||
      day > 31) {
    return null;
  }
  final date = DateTime.utc(year, month, day);
  if (date.month != month || date.day != day) return null;
  final dd = day.toString().padLeft(2, '0');
  return '$dd ${_months[month - 1]}, ${_weekdays[date.weekday - 1]}';
}

class PickupSpot {
  const PickupSpot({
    required this.id,
    required this.title,
    required this.address,
    this.metro,
    this.hours,
  });

  final String id;
  final String title;
  final String address;
  final String? metro;
  final String? hours;
}

/// Pickup chosen during this checkout. Cleared when the screen closes,
/// so the next visit does not open on the old point.
class CheckoutStore {
  CheckoutStore({FlutterSecureStorage? storage})
    : _storage = storage ?? secureStorage;

  CheckoutStore.memory() : _storage = null;

  static const key = 'checkout.pickups';

  final FlutterSecureStorage? _storage;
  String? _memory;
  var _empty = false;
  Future<void> _tail = Future.value();

  Future<List<SavedPoint>> read() async {
    if (_empty) return const [];
    final storage = _storage;
    final raw = storage == null ? _memory : await storage.read(key: key);
    return decodePoints(raw);
  }

  Future<void> write(List<SavedPoint> points) {
    _empty = points.isEmpty;
    final raw = points.isEmpty
        ? null
        : jsonEncode([for (final point in points) point.toJson()]);
    final storage = _storage;
    if (storage == null) {
      _memory = raw;
      return Future.value();
    }
    // Writes run in order, so leaving cannot be overwritten by an older save.
    final done = _tail.then((_) {
      if (raw == null) return storage.delete(key: key);
      return storage.write(key: key, value: raw);
    });
    _tail = done.then((_) {}, onError: (_, _) {});
    return done;
  }
}

List<SavedPoint> decodePoints(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    return const [];
  }
  if (decoded is! List) return const [];
  final points = <SavedPoint>[];
  for (final item in decoded) {
    final point = SavedPoint.fromJson(item);
    if (point != null) points.add(point);
  }
  return points;
}

/// Drops a second tap while the first one is still running.
class PayLock {
  var held = false;

  bool take() {
    if (held) return false;
    held = true;
    return true;
  }

  void release() => held = false;
}

CheckoutData readCheckout(Object? data) {
  final root = data is Map ? data : const {};
  final basket = root['basket'] is Map ? root['basket'] as Map : const {};
  final info = basket['additionalInfo'] is Map
      ? basket['additionalInfo'] as Map
      : const {};
  final user = root['userData'] is Map ? root['userData'] as Map : const {};
  return CheckoutData(
    cityName: _str(root['cityName']) ?? '',
    cityKladr: _str(root['cityKladr']),
    items: _items(basket['products'], canBuy: true),
    unavailable: _items(basket['cantBuyProducts'], canBuy: false),
    deliveries: [
      if (root['deliveries'] is List)
        for (final item in root['deliveries'] as List)
          if (item is Map) _delivery(item),
    ].whereType<CheckoutDelivery>().toList(),
    payments: [
      if (root['payments'] is List)
        for (final item in root['payments'] as List)
          if (item is Map) _payment(item),
    ].whereType<CheckoutPayment>().toList(),
    user: CheckoutUser(
      name: _str(user['name']) ?? '',
      email: _str(user['email']) ?? '',
      phone: _str(user['phone']) ?? '',
      mailing: user['showMailingCheckbox'] == true,
    ),
    deliveryPrice: _int(root['deliveryPrice']) ?? 0,
    totalBasePrice: _int(root['totalBasePrice']) ?? _int(basket['sum']) ?? 0,
    totalPrice: _int(root['totalPrice']) ?? _int(basket['chosenSum']) ?? 0,
    totalDiscount: _int(root['totalDiscount']) ?? 0,
    totalProducts: _int(root['totalProducts']) ?? 0,
    loyaltyToAdd: _int(info['loyaltyToAdd']) ?? 0,
    promoCode: _str(basket['promoCode']),
    promoError: _str(basket['promoError']),
  );
}

List<PickupSpot> readPickupSpots(Object? data) {
  return [
    for (final group in readPickupGroups(data))
      for (final place in group.places)
        PickupSpot(
          id: place.id,
          title: place.slotTitle(store: false),
          address: place.address,
          metro: place.metro,
          hours: place.hours,
        ),
  ];
}

CheckoutDelivery? chosenDelivery(CheckoutData data, CheckoutDraft draft) {
  final code = draft.deliveryCode;
  if (code != null) {
    for (final delivery in data.deliveries) {
      if (delivery.code == code) return delivery;
    }
  }
  return data.selectedDelivery;
}

CheckoutPayment? chosenPayment(CheckoutData data, CheckoutDraft draft) {
  final code = draft.paymentCode;
  if (code != null) {
    for (final payment in data.payments) {
      if (payment.code == code &&
          (payment.cardId ?? '') == (draft.cardId ?? '')) {
        return payment;
      }
    }
  }
  final delivery = chosenDelivery(data, draft);
  final selected = data.selectedPayment;
  if (blocksCash(delivery) && selected?.code == 'cash') return null;
  return selected;
}

bool isStoreDelivery(String? code) => code == 'omni' || code == 'omni2';

/// `omni2` is a backend variant of the same store pickup, not a parcel.
List<CheckoutShipment> _countedShipments(CheckoutDelivery delivery) {
  if (!isStoreDelivery(delivery.code)) return delivery.shipments;
  final counted = [
    for (final shipment in delivery.shipments)
      if (shipment.code != 'omni2') shipment,
  ];
  return counted.isEmpty ? delivery.shipments : counted;
}

/// Same goods in every shipment means alternative carriers, not two parcels.
bool splitDelivery(CheckoutDelivery delivery) {
  final shipments = _countedShipments(delivery);
  if (shipments.length < 2) return false;
  final sets = [for (final shipment in shipments) shipment.offers.keys.toSet()];
  final first = sets.first;
  for (final set in sets.skip(1)) {
    if (set.length != first.length || !set.containsAll(first)) return true;
  }
  return false;
}

List<CheckoutShipment> activeShipments(CheckoutDelivery delivery) {
  final shipments = _countedShipments(delivery);
  if (shipments.isEmpty) return const [];
  if (splitDelivery(delivery)) return shipments;
  return [shipments.first];
}

bool blocksCash(CheckoutDelivery? delivery) => delivery?.code == 'pickup';

bool asksForPoint(String? code) => code == 'pickup' || isStoreDelivery(code);

String pointButtonLabel(String code, {required bool chosen}) {
  final store = isStoreDelivery(code);
  if (chosen) return store ? AppText.otherStore : AppText.otherPoint;
  return store ? AppText.chooseStore : AppText.choosePoint;
}

bool showsSaveCard(CheckoutPayment? payment) {
  if (payment == null || payment.code != 'sber') return false;
  final card = payment.cardId;
  return card == null || card.isEmpty;
}

List<CheckoutItem> itemsFor(
  CheckoutShipment shipment,
  List<CheckoutItem> items,
) {
  final buyable = [
    for (final item in items)
      if (item.canBuy) item,
  ];
  if (shipment.offers.isEmpty) return buyable;
  final byId = {for (final item in buyable) '${item.productId}': item};
  final result = <CheckoutItem>[];
  for (final entry in shipment.offers.entries) {
    final item = byId[entry.key];
    if (item == null) continue;
    result.add(
      item.withQuantity(entry.value > 0 ? entry.value : item.quantity),
    );
  }
  return result;
}

String shipmentTitle(
  CheckoutDelivery delivery,
  CheckoutShipment shipment,
  int index,
) {
  if (!splitDelivery(delivery)) return AppText.yourItems;
  final name = shipment.name.trim();
  if (name.isNotEmpty) return name;
  return 'Отправление №${index + 1}';
}

String? firstMissing(CheckoutData data, CheckoutDraft draft) {
  final delivery = chosenDelivery(data, draft);
  if (delivery == null || !asksForPoint(delivery.code)) return null;
  final shipments = activeShipments(delivery);
  final filled = draft.points.values.any((id) => id.isNotEmpty);
  if (shipments.isEmpty) return filled ? null : delivery.code;
  if (isStoreDelivery(delivery.code) && !splitDelivery(delivery)) {
    return filled ? null : shipments.first.code;
  }
  for (final shipment in shipments) {
    final id = draft.points[shipment.code];
    if (id == null || id.isEmpty) return shipment.code;
  }
  return null;
}

bool orderIsSplit(CheckoutData data, CheckoutDraft draft) {
  final delivery = chosenDelivery(data, draft);
  if (delivery == null) return false;
  return splitDelivery(delivery);
}

String payLabel(CheckoutData data, CheckoutDraft draft) {
  if (orderIsSplit(data, draft)) return AppText.placeOrder;
  return '${AppText.pay} ${formatRubles(data.totalPrice)}';
}

String paymentCaption(CheckoutPayment payment, {required bool cashBlocked}) {
  if (payment.code == 'cash' && cashBlocked) return AppText.cashAtPickup;
  final reason = payment.inactiveReason;
  if (!payment.active && reason != null && reason.isNotEmpty) return reason;
  final card = payment.cardName;
  if (card != null && card.isNotEmpty) return card;
  return payment.description;
}

bool paymentEnabled(CheckoutPayment payment, {required bool cashBlocked}) {
  if (payment.code == 'cash' && cashBlocked) return false;
  return payment.active;
}

String deliveryCaption(CheckoutDelivery delivery) {
  final when = _when(delivery.term, delivery.dateFrom, delivery.dateTo);
  final price = delivery.price <= 0
      ? AppText.freeDelivery
      : formatRubles(delivery.price);
  if (when == null) return price;
  return '$when\n$price';
}

String bonusLine(int points) {
  if (points <= 0) return '';
  final grouped = formatRubles(points).replaceAll(' ₽', '');
  final mod10 = points % 10;
  final mod100 = points % 100;
  final word = mod10 == 1 && mod100 != 11
      ? 'бонус'
      : mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)
      ? 'бонуса'
      : 'бонусов';
  return '${AppText.bonusLead} $grouped $word';
}

String parcelsLead(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  final word = mod10 == 1 && mod100 != 11
      ? 'посылку'
      : mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)
      ? 'посылки'
      : 'посылок';
  return 'Доставим $count $word';
}

SavedPoint? pointFor(List<SavedPoint> saved, String shipment, String? id) {
  if (id == null || id.isEmpty) return null;
  for (final point in saved) {
    if (point.shipmentCode == shipment && point.id == id) return point;
  }
  return null;
}

/// One store covers both `omni` and `omni2` when the goods are the same.
bool oneStore(CheckoutData data, String deliveryCode) {
  if (!isStoreDelivery(deliveryCode)) return false;
  final delivery = chosenDelivery(
    data,
    CheckoutDraft(deliveryCode: deliveryCode),
  );
  if (delivery == null) return true;
  return !splitDelivery(delivery);
}

List<SavedPoint> rememberPoint(
  List<SavedPoint> saved,
  SavedPoint next, {
  required bool shareStore,
}) {
  return [
    for (final item in saved)
      if (!_replaced(item.shipmentCode, item.deliveryCode, next, shareStore))
        item,
    next,
  ];
}

Map<String, String> rememberChoice(
  Map<String, String> values,
  SavedPoint next,
  String? value, {
  required bool shareStore,
}) {
  return {
    for (final entry in values.entries)
      if (!_replaced(entry.key, next.deliveryCode, next, shareStore))
        entry.key: entry.value,
    if (value != null && value.isNotEmpty) next.shipmentCode: value,
  };
}

bool _replaced(
  String shipment,
  String delivery,
  SavedPoint next,
  bool shareStore,
) {
  if (shareStore &&
      isStoreDelivery(next.deliveryCode) &&
      isStoreDelivery(delivery) &&
      (shipment == 'omni' || shipment == 'omni2')) {
    return true;
  }
  return shipment == next.shipmentCode;
}

/// One store covers both `omni` and `omni2` when the goods are the same.
SavedPoint? selectedPoint(
  List<SavedPoint> saved,
  CheckoutDraft draft,
  String shipment,
  String deliveryCode, {
  bool shareStore = false,
}) {
  final direct = pointFor(saved, shipment, draft.points[shipment]);
  if (direct != null || !shareStore) return direct;
  for (final code in const ['omni', 'omni2']) {
    final point = pointFor(saved, code, draft.points[code]);
    if (point != null && point.deliveryCode == deliveryCode) return point;
  }
  return null;
}

CheckoutDraft adoptDraft(CheckoutDraft draft, CheckoutData data) {
  final delivery = chosenDelivery(data, draft);
  var payment = data.selectedPayment;
  if (blocksCash(delivery) && payment?.code == 'cash') {
    payment = null;
    for (final item in data.payments) {
      if (item.code == 'cash' || !item.active) continue;
      payment = item;
      break;
    }
  }
  return CheckoutDraft(
    deliveryCode: delivery?.code ?? draft.deliveryCode,
    paymentCode: payment?.code ?? draft.paymentCode,
    cardId: payment?.cardId,
    // A rejected code must not go out with the order.
    promoCode: data.promoError != null ? '' : data.promoCode ?? draft.promoCode,
    points: draft.points,
    warehouses: draft.warehouses,
    saveCard: draft.saveCard,
  );
}

Map<String, Object?> checkoutRequest({
  required String promoCode,
  String? deliveryCode,
  List<CheckoutShipment> shipments = const [],
  Map<String, String> points = const {},
  Map<String, String> warehouses = const {},
  String? paymentCode,
  String? cardId,
}) {
  return {
    'promotions': {
      'myCard': 'false',
      'promoCode': promoCode,
      'loyalty': 'false',
    },
    if (deliveryCode != null)
      'delivery': {
        'deliveryCode': deliveryCode,
        'shipments': [
          for (final shipment in shipments)
            {
              'shipmentCode': shipment.code,
              if ((points[shipment.code] ?? '').isNotEmpty)
                'pickupPointId': points[shipment.code],
              if ((warehouses[shipment.code] ?? '').isNotEmpty)
                'dispatchWarehouse': warehouses[shipment.code],
            },
        ],
      },
    if (paymentCode != null)
      'payment': {
        'paymentCode': paymentCode,
        if (cardId != null && cardId.isNotEmpty) 'cardId': cardId,
      },
  };
}

class OrderSlot {
  const OrderSlot({required this.date, this.intervalId});

  final String date;
  final String? intervalId;
}

class OrderCourier {
  const OrderCourier({
    required this.comment,
    required this.address,
    required this.slots,
  });

  final String comment;
  final Map<String, Object?> address;
  final Map<String, OrderSlot> slots;
}

class PlacedOrder {
  const PlacedOrder({required this.id, required this.url, required this.payed});

  final String id;
  final String url;
  final bool payed;
}

/// One created shipment. `buyerData` can hold nested objects, so only the
/// id, the pay link and the paid flag are read.
List<PlacedOrder> readPlacedOrders(Object? body) {
  if (body is! List) return const [];
  final orders = <PlacedOrder>[];
  for (final item in body) {
    if (item is! Map) continue;
    final order = item['order'];
    if (order is! Map) continue;
    final id = order['id'];
    if (id == null) continue;
    final url = item['url'];
    orders.add(
      PlacedOrder(
        id: '$id',
        url: url is String ? url : '',
        payed: order['payed'] == true,
      ),
    );
  }
  return orders;
}

String clientTimezone([Duration? offset]) {
  final value = offset ?? DateTime.now().timeZoneOffset;
  final sign = value.isNegative ? '-' : '+';
  final hours = value.inHours.abs();
  final minutes = value.inMinutes.abs() % 60;
  if (minutes == 0) return '$sign$hours';
  return '$sign$hours:${minutes.toString().padLeft(2, '0')}';
}

String orderPhone(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 11 && digits.startsWith('8')) {
    return '+7${digits.substring(1)}';
  }
  if (digits.length == 11 && digits.startsWith('7')) return '+$digits';
  if (digits.length == 10) return '+7$digits';
  return raw.trim();
}

/// `POST /api/order`. Null when the delivery or the payment is not chosen.
Map<String, Object?>? orderBody({
  required CheckoutData data,
  required CheckoutDraft draft,
  required String name,
  required String email,
  required String phone,
  required bool mailing,
  OrderCourier? courier,
  String? timezone,
}) {
  final delivery = chosenDelivery(data, draft);
  final payment = chosenPayment(data, draft);
  if (delivery == null || payment == null) return null;
  final shipments = <Map<String, Object?>>[];
  for (final shipment in outgoingShipments(draft, data)) {
    final point = draft.points[shipment.code];
    final slot = courier?.slots[shipment.code];
    shipments.add({
      'deliveryCode': shipment.code,
      if (point != null && point.isNotEmpty) 'pickupPointId': point,
      if (slot != null) 'dateDelivery': slot.date,
      if (slot?.intervalId != null) 'intervalId': slot!.intervalId,
    });
  }
  return {
    'delivery': {
      'id': delivery.id,
      'code': delivery.code,
      'price': delivery.price,
      'comment': courier?.comment ?? '',
      if (courier != null && courier.address.isNotEmpty)
        'address': courier.address,
      'shipments': shipments,
    },
    'promocode': draft.promoCode,
    'callForConfirm': false,
    'customer': {
      'fio': name.trim(),
      'email': email.trim(),
      'phone': orderPhone(phone),
    },
    'payment': {
      if (payment.id != null) 'id': payment.id,
      'code': payment.code,
      'name': payment.name,
      'description': payment.description,
      'shortLabel': payment.shortLabel,
      'additionalInfo': payment.cardId == null
          ? null
          : {
              'cardId': payment.cardId,
              if (payment.cardName != null) 'cardName': payment.cardName,
            },
      'image': null,
      'selected': true,
      'active': payment.active,
      'inactiveReason': payment.inactiveReason,
    },
    'useMyCard': false,
    'useLoyalty': false,
    'clientTimezone': timezone ?? clientTimezone(),
    'saveCard': draft.saveCard,
    'mailing': data.user.mailing && mailing,
  };
}

/// Ready stock at the chosen shop is `omni`. Anything else is `omni2`.
String storeShipmentCode(CheckoutDraft draft) {
  if ((draft.points['omni'] ?? '').isNotEmpty) return 'omni';
  if ((draft.points['omni2'] ?? '').isNotEmpty) return 'omni2';
  return 'omni';
}

List<CheckoutShipment> outgoingShipments(
  CheckoutDraft draft,
  CheckoutData? data,
) {
  if (isStoreDelivery(draft.deliveryCode)) {
    return [
      CheckoutShipment(
        code: storeShipmentCode(draft),
        name: '',
        offers: const {},
      ),
    ];
  }
  if (data != null && draft.deliveryCode != null) {
    final delivery = chosenDelivery(data, draft);
    if (delivery != null &&
        delivery.code == draft.deliveryCode &&
        delivery.shipments.isNotEmpty) {
      return delivery.shipments;
    }
  }
  return [
    for (final code in draft.points.keys)
      CheckoutShipment(code: code, name: '', offers: const {}),
  ];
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

String? _when(String? term, String? from, String? to) {
  if (term != null && term.trim().isNotEmpty) return term.trim();
  final start = _ruDate(from);
  final end = _ruDate(to);
  if (start == null) return null;
  if (end == null || start == end) return start;
  return '$start – $end';
}

String? _ruDate(String? raw) {
  if (raw == null || raw.length < 10) return null;
  final parts = raw.substring(0, 10).split('-');
  if (parts.length != 3) return null;
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (month == null || day == null || month < 1 || month > 12) return null;
  return '$day ${_months[month - 1]}';
}

List<CheckoutItem> _items(Object? raw, {required bool canBuy}) {
  if (raw is! List) return const [];
  final items = <CheckoutItem>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final id = _int(item['productId']);
    if (id == null) continue;
    final info = item['additionalInfo'];
    final extra = info is Map ? info : const {};
    items.add(
      CheckoutItem(
        productId: id,
        name: _str(item['name']) ?? '',
        picture: _str(item['picture']) ?? '',
        quantity: _int(item['quantity']) ?? 1,
        size: _str(extra['size']) ?? '',
        canBuy: canBuy && item['canBuy'] != false,
      ),
    );
  }
  return items;
}

CheckoutDelivery? _delivery(Map item) {
  final name = _str(item['name']);
  final id = _int(item['id']);
  if (name == null || id == null) return null;
  final raw = item['shipments'];
  return CheckoutDelivery(
    name: name,
    id: id,
    code: _str(item['code']) ?? '',
    price: _int(item['price']) ?? 0,
    selected: item['selected'] == true,
    term: _str(item['term']),
    dateFrom: _str(item['dateFrom']),
    dateTo: _str(item['dateTo']),
    payAttention: _str(item['payAttentionText']),
    shipments: [
      if (raw is List)
        for (final shipment in raw)
          if (shipment is Map) _shipment(shipment),
    ].whereType<CheckoutShipment>().toList(),
  );
}

CheckoutShipment? _shipment(Map item) {
  final code = _str(item['deliveryCode']);
  if (code == null || code.isEmpty) return null;
  return CheckoutShipment(
    code: code,
    name: _str(item['name']) ?? '',
    offers: _offers(item['availableOffers']),
  );
}

Map<String, int> _offers(Object? raw) {
  if (raw is Map) {
    final offers = <String, int>{};
    for (final entry in raw.entries) {
      final qty = _int(entry.value) ?? 1;
      offers['${entry.key}'] = qty;
    }
    return offers;
  }
  if (raw is List) {
    return {for (final id in raw) '$id': 1};
  }
  return const {};
}

CheckoutPayment? _payment(Map item) {
  final code = _str(item['code']);
  final name = _str(item['name']);
  if (code == null || name == null) return null;
  final info = item['additionalInfo'];
  final extra = info is Map ? info : const {};
  final label = _str(item['shortLabel']);
  return CheckoutPayment(
    code: code,
    name: name,
    description: _str(item['description']) ?? '',
    selected: item['selected'] == true,
    active: item['active'] != false,
    id: _int(item['id']),
    shortLabel: label == null || label.isEmpty ? null : label,
    cardId: _str(extra['cardId']),
    cardName: _str(extra['cardName']),
    inactiveReason: _str(item['inactiveReason']),
  );
}

String? _str(Object? value) {
  if (value is! String) return null;
  return value;
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is double && value.isFinite) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
