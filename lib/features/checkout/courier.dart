import '../../core/format.dart';
import '../../web_pages.dart';
import 'checkout.dart';

/// Cart deliveries that ask for a street and a slot instead of a point.
/// `post` is Russian Post. It keeps its own shipment codes.
bool isCourier(String? code) => code == 'delivery' || code == 'post';

const combinedCode = 'combined';

class CourierAddress {
  const CourierAddress({
    required this.name,
    required this.city,
    required this.street,
    required this.house,
    required this.apartment,
    this.id,
    this.cityId,
    this.streetId,
    this.houseId,
    this.kladr,
    this.zipcode,
  });

  final int? id;
  final String name;
  final String city;
  final String? cityId;
  final String street;
  final String? streetId;
  final String house;
  final String? houseId;
  final String apartment;
  final String? kladr;
  final String? zipcode;

  String get streetLine {
    if (street.isEmpty) return name;
    final houseBit = house.isEmpty ? '' : ', д. $house';
    return 'ул. $street$houseBit';
  }
}

/// One parcel inside an interval. A combined window lists both, and each
/// keeps its own id and hours.
class CourierPart {
  const CourierPart({
    required this.code,
    required this.id,
    required this.from,
    required this.to,
  });

  final String code;
  final String id;
  final String from;
  final String to;
}

class CourierSlot {
  const CourierSlot({
    required this.date,
    required this.from,
    required this.to,
    required this.fitting,
    required this.partial,
    this.price,
    this.id,
    this.express = false,
    this.parts = const [],
  });

  final String date;
  final String from;
  final String to;
  final bool fitting;
  final bool partial;
  final int? price;

  /// First parcel id. A combined slot also keeps every parcel in [parts].
  final String? id;
  final bool express;
  final List<CourierPart> parts;

  String get range => '$from - $to';

  bool sameTime(CourierSlot other) =>
      date == other.date && from == other.from && to == other.to;
}

class CourierGroup {
  const CourierGroup(this.code, this.slots);

  final String code;
  final List<CourierSlot> slots;
}

class CourierIntervals {
  const CourierIntervals({
    required this.shipments,
    required this.combined,
    required this.express,
  });

  final List<CourierGroup> shipments;
  final List<CourierSlot> combined;
  final List<CourierSlot> express;

  bool get hasRegular =>
      shipments.any((group) => group.slots.isNotEmpty) || combined.isNotEmpty;
}

enum SlotGap { date, time, both }

List<CourierAddress> readCourierAddresses(Object? data) {
  if (data is! Map) return const [];
  final profiles = data['profiles'];
  if (profiles is! List) return const [];
  final result = <CourierAddress>[];
  for (final item in profiles) {
    final address = _address(item);
    if (address != null) result.add(address);
  }
  return result;
}

CourierIntervals readCourierIntervals(Object? data) {
  if (data is! Map) {
    return const CourierIntervals(shipments: [], combined: [], express: []);
  }
  final shipments = <CourierGroup>[];
  final express = <CourierSlot>[];
  final byShipments = data['byShipments'];
  if (byShipments is List) {
    for (final item in byShipments) {
      if (item is! Map) continue;
      final code = item['deliveryCode'];
      if (code is! String || code.isEmpty) continue;
      final slots = _slots(item['intervals']);
      if (_expressCode(code)) {
        express.addAll(slots);
        continue;
      }
      final regular = [
        for (final slot in slots)
          if (!slot.express) slot,
      ];
      express.addAll([
        for (final slot in slots)
          if (slot.express) slot,
      ]);
      if (regular.isNotEmpty) shipments.add(CourierGroup(code, regular));
    }
  }
  return CourierIntervals(
    shipments: shipments,
    combined: _slots(data['combined']),
    express: express,
  );
}

/// House number is required. Without it the intervals call has nothing to ask.
({String street, String house})? splitStreetLine(String raw) {
  var text = raw.trim();
  if (text.isEmpty) return null;
  text = text.replaceFirst(
    RegExp(r'^(ул\.?|улица)\s+', caseSensitive: false),
    '',
  );
  final marked = RegExp(
    r'(?:,|\s)\s*(?:д\.?|дом)\s*(\d+\w*)\s*$',
    caseSensitive: false,
  ).firstMatch(text);
  final tail = marked ?? RegExp(r'(?:,|\s)\s*(\d+\w*)\s*$').firstMatch(text);
  if (tail == null) return null;
  final street = text
      .substring(0, tail.start)
      .replaceAll(RegExp(r'[,\s]+$'), '')
      .trim();
  final house = tail.group(1);
  if (street.isEmpty || house == null || house.isEmpty) return null;
  return (street: street, house: house);
}

String composeAddress({
  required String city,
  required String street,
  required String house,
  String apartment = '',
}) {
  final apt = apartment.trim().isEmpty ? '' : ', кв. ${apartment.trim()}';
  return 'г $city, ул. $street, д. $house$apt';
}

class AddressHit {
  const AddressHit({
    required this.value,
    required this.city,
    required this.cityKladrId,
    required this.street,
    required this.streetKladrId,
    required this.house,
    required this.kladrId,
    this.houseKladrId,
    this.zipcode = '',
    this.region = '',
    this.blockType = '',
    this.block = '',
  });

  final String value;
  final String city;
  final String cityKladrId;
  final String street;
  final String streetKladrId;
  final String house;
  final String kladrId;
  final String? houseKladrId;
  final String zipcode;
  final String region;
  final String blockType;
  final String block;

  bool get hasHouse => house.isNotEmpty;

  /// House with its block, as the site sends it: «7 к 2».
  String get houseWithBlock =>
      [house, blockType, block].where((part) => part.isNotEmpty).join(' ');

  /// House kladr when DaData has one, otherwise the suggestion kladr.
  String get buildingId {
    final houseId = houseKladrId;
    if (houseId != null && houseId.isNotEmpty) return houseId;
    return kladrId;
  }

  String get streetLine {
    if (street.isEmpty) return value;
    final houseBit = house.isEmpty ? '' : ', д $house';
    return 'ул $street$houseBit';
  }
}

/// DaData reads `query` and `locations`. `cityKladrId` and `region` are the
/// checkout values from the sample. `type` had no value there, so it is absent.
/// A display name such as «Санкт-Петербург и ЛО» is not a DaData city: that
/// query returns no rows.
Map<String, Object?> dadataBody({
  required String query,
  required String cityKladrId,
  required String region,
}) {
  final place = region.trim().toLowerCase();
  final kladr = cityKladrId.trim();
  final known = RegExp(r'^\d{11,}$').hasMatch(kladr);
  return {
    'query': query,
    if (kladr.isNotEmpty) 'cityKladrId': kladr,
    if (place.isNotEmpty) 'region': place,
    if (known)
      'locations': [
        {'kladr_id': kladr},
      ],
  };
}

const dadataRegions = {
  'Москва': 'московская',
  'Санкт-Петербург и ЛО': 'ленинградская',
};

/// Region sent with a DaData query. Unknown cities send nothing.
String dadataRegion(String cityName) {
  final name = cityName.trim();
  return dadataRegions[name] ?? dadataRegions[dadataCity(name)] ?? '';
}

String dadataCity(String city) {
  final place = city.trim();
  final tail = place.toLowerCase().indexOf(' и ');
  if (tail <= 0) return place;
  return place.substring(0, tail).trim();
}

String dadataQuery(String city, String typed) {
  final text = typed.trim();
  if (text.isEmpty) return '';
  final place = dadataCity(city);
  if (place.isEmpty || text.toLowerCase().contains(place.toLowerCase())) {
    return text;
  }
  final lead = place.startsWith('г ') ? place : 'г $place';
  return '$lead, $text';
}

List<AddressHit> readAddressHits(Object? data) {
  if (data is! Map) return const [];
  final rows = data['suggestions'];
  if (rows is! List) return const [];
  final result = <AddressHit>[];
  for (final row in rows) {
    if (row is! Map) continue;
    final value = row['value'];
    final raw = row['data'];
    if (value is! String || value.isEmpty || raw is! Map) continue;
    final street = _text(raw['street']) ?? '';
    final house = _text(raw['house']) ?? '';
    result.add(
      AddressHit(
        value: value,
        city: _text(raw['city']) ?? '',
        cityKladrId: _text(raw['city_kladr_id']) ?? '',
        street: street,
        streetKladrId: _text(raw['street_kladr_id']) ?? '',
        house: house,
        kladrId: _text(raw['kladr_id']) ?? '',
        houseKladrId: _text(raw['house_kladr_id']),
        zipcode: _text(raw['postal_code']) ?? '',
        region: _text(raw['region']) ?? '',
        blockType: _text(raw['block_type']) ?? '',
        block: _text(raw['block']) ?? '',
      ),
    );
  }
  return result;
}

Map<String, Object?> intervalsBody({
  required String city,
  required String fullAddress,
  required List<String> deliveryTypes,
  String? street,
  String? streetId,
  String? cityId,
  String? building,
  String? buildingId,
}) {
  return {
    'deliveryTypes': deliveryTypes,
    'city': city,
    'fullAddress': fullAddress,
    if (street != null && street.isNotEmpty) 'street': street,
    if (streetId != null && streetId.isNotEmpty) 'streetId': streetId,
    if (cityId != null && cityId.isNotEmpty) 'cityId': cityId,
    if (building != null && building.isNotEmpty) 'building': building,
    if (buildingId != null && buildingId.isNotEmpty) 'buildingId': buildingId,
  };
}

List<CourierGroup> alignGroups(
  List<CheckoutShipment> shipments,
  List<CourierGroup> groups,
) {
  if (shipments.isEmpty) return groups;
  if (groups.length == 1 && shipments.length == 1) return groups;
  return [for (final shipment in shipments) _match(groups, shipment.code)];
}

List<String> slotDates(List<CourierSlot> slots) {
  final dates = slots.map((slot) => slot.date).toSet().toList()..sort();
  return dates;
}

String? nearestDate(List<CourierSlot> slots) {
  final dates = slotDates(slots);
  if (dates.isEmpty) return null;
  return dates.first;
}

List<CourierSlot> timesOn(List<CourierSlot> slots, String date) {
  final list = [
    for (final slot in slots)
      if (slot.date == date) slot,
  ]..sort((a, b) => a.from.compareTo(b.from));
  return list;
}

SlotGap? slotGap({
  required String? date,
  required CourierSlot? time,
  required List<CourierSlot> slots,
}) {
  final hadDate = date != null && date.isNotEmpty;
  final hadTime = time != null;
  if (!hadDate && !hadTime) return null;
  final dateOk = hadDate && slots.any((slot) => slot.date == date);
  final timeOk = hadTime && slots.any((slot) => slot.sameTime(time));
  if (hadDate && hadTime && !dateOk && !timeOk) return SlotGap.both;
  if (hadDate && !dateOk) return SlotGap.date;
  if (hadTime && !timeOk) return SlotGap.time;
  return null;
}

String slotMessage(SlotGap gap) {
  return switch (gap) {
    SlotGap.date => AppText.dateGone,
    SlotGap.time => AppText.timeGone,
    SlotGap.both => AppText.slotGone,
  };
}

String serviceCaption(CourierSlot slot) {
  if (!slot.fitting) return AppText.withoutFitting;
  if (slot.partial) return AppText.withFittingPartial;
  return AppText.withFittingOnly;
}

String courierDateLabel(String iso) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  return '${dayMonth(date)}, ${ruWeekdays[date.weekday - 1]}';
}

String courierDay(String iso, {DateTime? today}) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  final now = today ?? DateTime.now();
  if (date.year == now.year && date.month == now.month && date.day == now.day) {
    return AppText.today;
  }
  return dayMonth(date);
}

String paceLine(String date, int count, {DateTime? today}) {
  final day = courierDay(date, today: today);
  final when = day == AppText.today ? 'сегодня' : 'с $day';
  return '$when, ${counted(count, 'доставка', 'доставки', 'доставок')}';
}

String expressLine(CourierSlot slot, {DateTime? today}) {
  final when = courierDay(slot.date, today: today);
  final price = slot.price;
  if (price == null) return when;
  return '$when, ${formatRubles(price)}';
}

/// Buyable lines no courier shipment named. Empty offers mean the shipment
/// did not restrict the cart, so nothing is singled out.
List<CheckoutItem> courierLeftOut(
  CheckoutDelivery delivery,
  List<CheckoutItem> items,
) {
  final named = delivery.shipments.any(
    (shipment) => shipment.offers.isNotEmpty,
  );
  if (!named) return const [];
  final covered = <String>{
    for (final shipment in delivery.shipments) ...shipment.offers.keys,
  };
  return [
    for (final item in items)
      if (item.canBuy && !covered.contains('${item.productId}')) item,
  ];
}

CourierGroup _match(List<CourierGroup> groups, String code) {
  for (final group in groups) {
    if (group.code == code) return group;
  }
  return CourierGroup(code, const []);
}

bool _expressCode(String code) => code.toLowerCase().contains('express');

CourierAddress? _address(Object? item) {
  if (item is! Map) return null;
  final name = item['name'];
  final props = item['properties'];
  final values = <String, String>{};
  if (props is List) {
    for (final prop in props) {
      if (prop is! Map) continue;
      final code = prop['code'];
      if (code is! String) continue;
      final value = _text(prop['value']);
      if (value != null) values[code] = value;
    }
  }
  final street = values['DELIVERY_ADDRESS_STREET'] ?? '';
  final label = name is String ? name.trim() : '';
  if (label.isEmpty && street.isEmpty) return null;
  final id = item['id'];
  return CourierAddress(
    id: id is int ? id : null,
    name: label.isEmpty ? street : label,
    city: values['DELIVERY_ADDRESS_CITY'] ?? '',
    cityId: values['DELIVERY_ADDRESS_CITY_ID'],
    street: street,
    streetId: values['DELIVERY_ADDRESS_STREET_ID'],
    house: values['DELIVERY_ADDRESS_HOUSE'] ?? '',
    houseId: values['DELIVERY_ADDRESS_HOUSE_ID'],
    apartment: values['DELIVERY_ADDRESS_APARTMENT'] ?? '',
    kladr: values['DELIVERY_ADDRESS_KLADR_CODE'],
    zipcode: values['DELIVERY_ADDRESS_ZIPCODE'],
  );
}

String? _text(Object? value) {
  if (value == null) return null;
  final text = '$value'.trim();
  return text.isEmpty ? null : text;
}

List<CourierSlot> _slots(Object? raw) {
  if (raw is! List) return const [];
  final result = <CourierSlot>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final date = item['date'];
    final from = item['from'];
    final to = item['to'];
    if (date is! String || from is! String || to is! String) continue;
    final service = _strings(item['service']);
    String? id;
    var price = _money(item);
    final parts = <CourierPart>[];
    final nested = item['shipments'];
    if (nested is List) {
      for (final shipment in nested) {
        if (shipment is! Map) continue;
        final rawId = shipment['id'];
        final code = shipment['deliveryCode'];
        final partFrom = shipment['from'];
        final partTo = shipment['to'];
        if (rawId is String && rawId.isNotEmpty) {
          id ??= rawId;
          if (code is String && code.isNotEmpty) {
            parts.add(
              CourierPart(
                code: code,
                id: rawId,
                from: partFrom is String && partFrom.isNotEmpty
                    ? partFrom
                    : from,
                to: partTo is String && partTo.isNotEmpty ? partTo : to,
              ),
            );
          }
        }
        price ??= _money(shipment);
        if (service.isEmpty) service.addAll(_strings(shipment['service']));
      }
    }
    final express = service.any(
      (item) => item.toLowerCase().contains('express'),
    );
    result.add(
      CourierSlot(
        date: date,
        from: from,
        to: to,
        fitting: service.contains('fitting') && !express,
        partial: service.contains('partialDelivery'),
        price: price,
        id: id,
        express: express,
        parts: parts,
      ),
    );
  }
  return result;
}

List<String> _strings(Object? raw) {
  if (raw is! List) return [];
  return [
    for (final item in raw)
      if (item is String && item.isNotEmpty) item,
  ];
}

int? _money(Map raw) {
  for (final key in ['price', 'cost', 'deliveryPrice']) {
    final value = readInt(raw[key]);
    if (value != null) return value;
  }
  return null;
}
