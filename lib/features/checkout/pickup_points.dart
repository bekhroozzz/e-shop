/// Pickup points and stores from `GET /api/delivery/pickup-points/{id}`.
library;

import 'dart:math' as math;

class PickupStockItem {
  const PickupStockItem(this.id, this.picture);

  final String id;
  final String picture;
}

class PickupGroup {
  const PickupGroup({
    required this.name,
    required this.services,
    required this.places,
  });

  final String name;
  final List<String> services;
  final List<PickupPlace> places;
}

class PickupProduct {
  const PickupProduct({
    required this.id,
    required this.image,
    required this.available,
    required this.stock,
    required this.lastOne,
  });

  final String id;
  final String image;
  final bool available;
  final int stock;
  final bool lastOne;
}

class PickupPlace {
  const PickupPlace({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.iconBrand,
    required this.brandLabel,
    required this.groupServices,
    required this.services,
    required this.hours,
    required this.metro,
    required this.metroColor,
    required this.payments,
    required this.dateLabel,
    required this.shipmentCode,
    required this.products,
    required this.stockSum,
    required this.offerCount,
    this.warehouse,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String iconBrand;
  final String brandLabel;

  /// Services of the carrier group. Used when the point itself has none.
  final List<String> groupServices;

  /// Null means the point did not send its own list.
  final List<String>? services;
  final String? hours;
  final String? metro;
  final String? metroColor;
  final String? payments;
  final String? dateLabel;
  final String shipmentCode;
  final List<PickupProduct> products;
  final int stockSum;
  final int offerCount;

  /// `additionalInfo.dispatchWarehouse` from the points list.
  final String? warehouse;

  bool get onMap => latitude != 0 || longitude != 0;

  bool get fitting {
    final own = services;
    if (own != null) return own.contains('fitting');
    return groupServices.contains('fitting');
  }

  /// Units in the store, then how many cart lines the point can take.
  int get rank {
    if (stockSum > 0) return stockSum;
    final ready = products.where((item) => item.available).length;
    if (ready > 0) return ready;
    return offerCount;
  }

  String get availability {
    if (products.isEmpty) return '';
    final ready = products.where((item) => item.available).length;
    if (ready <= 0) return '';
    if (ready >= products.length) return 'Доступны все товары';
    return 'Доступно $ready ${_goods(ready)} из ${products.length}';
  }

  String slotTitle({required bool store}) {
    if (store || brandLabel.isEmpty) return name;
    return 'Пункт выдачи «$brandLabel»';
  }
}

List<PickupGroup> readPickupGroups(
  Object? data, {
  List<PickupStockItem> items = const [],
  bool store = false,
  String shipmentCode = '',
}) {
  if (data is! List) return const [];
  final groups = <PickupGroup>[];
  for (final group in data) {
    if (group is! Map) continue;
    final name = _str(group['tkName']) ?? '';
    final services = _strings(group['services']) ?? const <String>[];
    final nested = group['pickupPoints'];
    final raw = nested is List ? nested : <Object?>[group];
    final places = <PickupPlace>[];
    for (final item in raw) {
      final place = _place(
        item,
        groupName: name,
        groupServices: services,
        items: items,
        store: store,
        shipmentCode: shipmentCode,
      );
      if (place != null) places.add(place);
    }
    if (places.isEmpty) continue;
    groups.add(PickupGroup(name: name, services: services, places: places));
  }
  return groups;
}

List<PickupPlace> visiblePlaces(
  List<PickupGroup> groups, {
  required bool fittingOnly,
  required Set<String> brands,
}) {
  final source = [
    for (final group in groups)
      if (!fittingOnly || group.services.contains('fitting')) group,
  ];
  final active = brands.isEmpty || brands.length >= source.length
      ? null
      : brands;
  return [
    for (final group in source)
      if (active == null || active.contains(group.name))
        for (final place in group.places)
          if (!fittingOnly || place.fitting) place,
  ];
}

/// Most goods in stock first. Equal stock keeps the API order.
List<PickupPlace> byStock(List<PickupPlace> places) {
  final indexed = places.indexed.toList();
  indexed.sort((a, b) {
    final rank = b.$2.rank.compareTo(a.$2.rank);
    if (rank != 0) return rank;
    return a.$1.compareTo(b.$1);
  });
  return [for (final item in indexed) item.$2];
}

List<PickupPlace> searchPlaces(List<PickupPlace> places, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return const [];
  return [
    for (final place in places)
      if (place.name.toLowerCase().contains(needle) ||
          place.address.toLowerCase().contains(needle))
        place,
  ];
}

/// Brand pin from `tkName`. Omni and unknown carriers use the default pin.
String markerAsset(String brand) {
  final key = switch (brand.toLowerCase()) {
    'cdek' => 'cdek',
    '5post' || 'fivepost' => '5post',
    'boxberry' => 'boxberry',
    'lamoda' => 'lamoda',
    'yandex' || 'yandexdelivery' || 'yandexnextdaydelivery' => 'yandex',
    'dpd' => 'dpd',
    _ => '',
  };
  if (key.isEmpty) return 'assets/icons/map/marker.png';
  return 'assets/icons/map/marker-$key.png';
}

PickupPlace? _place(
  Object? item, {
  required String groupName,
  required List<String> groupServices,
  required List<PickupStockItem> items,
  required bool store,
  required String shipmentCode,
}) {
  if (item is! Map) return null;
  final id = item['id'];
  if (id == null) return null;
  final info = item['additionalInfo'];
  final extra = info is Map ? info : const {};
  final pointBrand = _str(item['tkName']);
  final shipment = _shipment(item, shipmentCode);
  final offers = _offers(item, shipment);
  final stocks = _intMap(item['productStocks']);
  final images = _strMap(item['productImages']);
  final products = !store || items.isEmpty
      ? const <PickupProduct>[]
      : [
          for (final product in items)
            PickupProduct(
              id: product.id,
              image: images[product.id] ?? product.picture,
              available: offers.containsKey(product.id),
              stock: stocks[product.id] ?? offers[product.id] ?? 0,
              lastOne:
                  offers.containsKey(product.id) &&
                  shipment != 'omni2' &&
                  (stocks[product.id] ?? offers[product.id] ?? 0) < 2,
            ),
        ];
  return PickupPlace(
    id: '$id',
    name: _str(item['name']) ?? '',
    address: _str(item['address']) ?? '',
    latitude: _double(item['latitude']) ?? 0,
    longitude: _double(item['longitude']) ?? 0,
    iconBrand: (pointBrand ?? groupName).toLowerCase(),
    brandLabel: groupName.isNotEmpty ? groupName : (pointBrand ?? ''),
    groupServices: groupServices,
    services: _strings(item['services']),
    hours: _str(item['workTime']) ?? _str(extra['workTime']),
    metro: _metroName(item, extra),
    metroColor: _metroColor(item, extra),
    payments: _str(extra['payments']) ?? _str(extra['payment_methods']),
    dateLabel: _str(extra['dateFromFormatted']) ?? _str(extra['dateFrom']),
    shipmentCode: shipment,
    products: products,
    stockSum: stocks.values.fold(0, (sum, value) => sum + value),
    offerCount: offers.length,
    warehouse: _str(extra['dispatchWarehouse']),
  );
}

/// `GET /api/delivery/pickup-point/{deliveryId}/{id}`.
class PickupDetail {
  const PickupDetail({
    this.name,
    this.address,
    this.hours,
    this.metro,
    this.attention,
    this.rules,
    this.payments,
    this.dateFrom,
    this.dateTo,
    this.storeDays,
    this.warehouse,
  });

  final String? name;
  final String? address;
  final String? hours;
  final String? metro;
  final String? attention;
  final String? rules;
  final String? payments;
  final String? dateFrom;
  final String? dateTo;
  final String? storeDays;
  final String? warehouse;
}

PickupDetail? readPickupDetail(Object? data) {
  if (data is! Map) return null;
  final info = data['additionalInfo'];
  final extra = info is Map ? info : const {};
  final detail = PickupDetail(
    name: _str(data['name']),
    address: _str(data['address']),
    hours: _str(data['workTime']),
    metro: _str(data['metro']),
    attention: _str(data['payAttentionText']),
    rules: _str(extra['deliveryRules']),
    payments: _str(extra['payments']),
    dateFrom: _str(data['deliveryDateMin']),
    dateTo: _str(data['deliveryDateMax']),
    storeDays: _str(extra['storeDays']),
    warehouse: _str(extra['dispatchWarehouse']),
  );
  if (detail.name == null &&
      detail.address == null &&
      detail.warehouse == null) {
    return null;
  }
  return detail;
}

/// Kilometers between two WGS84 points.
double kmBetween(double lat1, double lon1, double lat2, double lon2) {
  const earth = 6371.0;
  const deg = math.pi / 180;
  final dLat = (lat2 - lat1) * deg;
  final dLon = (lon2 - lon1) * deg;
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(lat1 * deg) *
          math.cos(lat2 * deg) *
          math.pow(math.sin(dLon / 2), 2);
  return earth * 2 * math.atan2(math.sqrt(a.toDouble()), math.sqrt(1 - a));
}

/// Closer than this, zooming cannot pull two pins apart.
const stackedMeters = 15.0;

/// True when every point sits on the same spot, so a cluster tap cannot split them.
bool sameSpot(List<PickupPlace> places) {
  if (places.length < 2) return false;
  final box = boundsOf(places);
  return kmBetween(box.south, box.west, box.north, box.east) * 1000 <=
      stackedMeters;
}

/// Bounding box of [places], which must not be empty.
({double north, double south, double east, double west}) boundsOf(
  List<PickupPlace> places,
) {
  var north = places.first.latitude;
  var south = north;
  var east = places.first.longitude;
  var west = east;
  for (final place in places.skip(1)) {
    north = math.max(north, place.latitude);
    south = math.min(south, place.latitude);
    east = math.max(east, place.longitude);
    west = math.min(west, place.longitude);
  }
  return (north: north, south: south, east: east, west: west);
}

/// `6,8 км`. A zero distance stays hidden, same as the site.
String? kmLabel(double km) {
  final rounded = (km * 100).round() / 100;
  if (rounded == 0) return null;
  final text = rounded
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '')
      .replaceAll('.', ',');
  return '$text км';
}

String? _metroName(Map item, Map extra) {
  final raw = extra['metro'] ?? item['metro'];
  if (raw is Map) return _str(raw['name']);
  return _str(raw);
}

String? _metroColor(Map item, Map extra) {
  final raw = extra['metro'] ?? item['metro'];
  if (raw is Map) {
    return _str(raw['color']) ?? _str(extra['metroColor']);
  }
  return _str(extra['metroColor']);
}

/// `omni` when the shop can hand over at least one item now, otherwise `omni2`.
String _shipment(Map item, String fallback) {
  final offers = item['availableOffers'];
  if (offers is! Map) return fallback;
  final now = offers['omni'];
  final later = offers['omni2'];
  if (now is! Map && later is! Map) return fallback;
  return now is Map && now.isNotEmpty ? 'omni' : 'omni2';
}

Map<String, int> _offers(Map item, String shipment) {
  final offers = item['availableOffers'];
  if (offers is! Map) return const {};
  final nested = offers[shipment];
  if (nested is Map) return _intMap(nested);
  final flat = offers.keys.every((key) => key != 'omni' && key != 'omni2');
  if (flat) return _intMap(offers);
  return const {};
}

Map<String, int> _intMap(Object? raw) {
  if (raw is! Map) return const {};
  final values = <String, int>{};
  for (final entry in raw.entries) {
    final value = _int(entry.value);
    if (value == null) continue;
    values['${entry.key}'] = value;
  }
  return values;
}

Map<String, String> _strMap(Object? raw) {
  if (raw is! Map) return const {};
  final values = <String, String>{};
  for (final entry in raw.entries) {
    final value = _str(entry.value);
    if (value == null || value.isEmpty) continue;
    values['${entry.key}'] = value;
  }
  return values;
}

List<String>? _strings(Object? raw) {
  if (raw is! List) return null;
  return [
    for (final item in raw)
      if (item is String) item,
  ];
}

String _goods(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) return 'товар';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return 'товара';
  }
  return 'товаров';
}

String? _str(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed;
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is double && value.isFinite) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _double(Object? value) {
  if (value is double && value.isFinite) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
