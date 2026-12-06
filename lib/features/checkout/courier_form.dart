import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_text_field.dart';
import '../../web_pages.dart';
import 'checkout.dart';
import 'courier.dart';

String? _filled(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? null : text;
}

/// Courier address, intervals and the date rows. Pickup stays on the page.
class CourierForm extends StatefulWidget {
  const CourierForm({
    super.key,
    required this.delivery,
    required this.items,
    required this.cityName,
    this.unavailable = const [],
    this.onTip,
    this.keyFor,
    this.loadAddresses,
    this.loadIntervals,
    this.suggest,
  });

  final CheckoutDelivery delivery;
  final List<CheckoutItem> items;
  final List<CheckoutItem> unavailable;
  final String cityName;
  final void Function(BuildContext anchor, String key, String size)? onTip;
  final GlobalKey Function(String code)? keyFor;
  final Future<List<CourierAddress>> Function()? loadAddresses;
  final Future<CourierIntervals> Function(Map<String, Object?> body)?
  loadIntervals;
  final Future<List<AddressHit>> Function(String query)? suggest;

  @override
  State<CourierForm> createState() => CourierFormState();
}

class CourierFormState extends State<CourierForm> {
  final _street = TextEditingController();
  final _apt = TextEditingController();
  final _entrance = TextEditingController();
  final _floor = TextEditingController();
  final _comment = TextEditingController();
  final _owned = <String, GlobalKey>{};

  var _addresses = const <CourierAddress>[];
  CourierAddress? _selected;
  var _adding = false;
  var _loadingAddresses = true;
  var _loadingSlots = false;
  CourierIntervals? _slots;
  String? _addressError;
  var _asked = false;
  var _express = false;
  var _sameDay = false;
  String? _open;
  String? _fetchedFor;
  var _ticket = 0;
  Timer? _debounce;
  final _dates = <String, String>{};
  final _times = <String, CourierSlot>{};
  final _stale = <String, SlotGap>{};
  var _hits = const <AddressHit>[];
  AddressHit? _hit;
  var _applyingHit = false;

  @override
  void initState() {
    super.initState();
    _street.addListener(_onStreet);
    _apt.addListener(_onApartment);
    _entrance.addListener(_rebuild);
    _floor.addListener(_rebuild);
    _comment.addListener(_rebuild);
    _loadAddresses();
  }

  @override
  void didUpdateWidget(CourierForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cityName != widget.cityName) {
      _startNew();
      _loadAddresses();
      return;
    }
    if (_codes(oldWidget.delivery) != _codes(widget.delivery) &&
        _body() != null) {
      _fetch();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _street.dispose();
    _apt.dispose();
    _entrance.dispose();
    _floor.dispose();
    _comment.dispose();
    super.dispose();
  }

  /// Refreshes intervals, then the id to scroll to. Null means pay can continue.
  Future<String?> markMissing() async {
    if (_body() != null) await _fetch();
    if (!mounted) return null;
    final slots = _slots;
    if (_express && slots != null && slots.express.isNotEmpty) return null;
    if (_addressError != null || _body() == null) return 'courier-street';
    for (final group in _choiceGroups()) {
      if (group.slots.isEmpty) continue;
      if (_stale[group.code] != null || _times[group.code] == null) {
        setState(() => _asked = true);
        return 'courier-time-${group.code}';
      }
    }
    if (slots == null || !slots.hasRegular) return 'courier-street';
    return null;
  }

  OrderCourier place() {
    return OrderCourier(
      comment: _comment.text.trim(),
      address: _orderAddress(),
      slots: _orderSlots(),
    );
  }

  Map<String, OrderSlot> _orderSlots() {
    final shipments = activeShipments(widget.delivery);
    final slots = _slots;
    if (_express && slots != null && slots.express.isNotEmpty) {
      return _spread(shipments, slots.express.first);
    }
    if (_sameDay && slots != null && slots.combined.isNotEmpty) {
      final chosen = _times[combinedCode];
      if (chosen == null) return const {};
      return _spread(shipments, chosen);
    }
    return {
      for (final shipment in shipments)
        if (_times[shipment.code] != null)
          shipment.code: OrderSlot(
            date: _times[shipment.code]!.date,
            intervalId: _times[shipment.code]!.id,
          ),
    };
  }

  Map<String, OrderSlot> _spread(
    List<CheckoutShipment> shipments,
    CourierSlot slot,
  ) {
    return {
      for (final shipment in shipments)
        shipment.code: OrderSlot(
          date: slot.date,
          intervalId: _partId(slot, shipment.code),
        ),
    };
  }

  String? _partId(CourierSlot slot, String code) {
    for (final part in slot.parts) {
      if (part.code == code) return part.id;
    }
    return slot.id;
  }

  Map<String, Object?> _orderAddress() {
    final apt = _apt.text.trim();
    final porch = _entrance.text.trim();
    final floor = _floor.text.trim();
    final saved = _adding ? null : _selected;
    if (saved != null) {
      return {
        'addressText': saved.name,
        'city': saved.city,
        'cityId': ?_filled(saved.cityId),
        'street': saved.street,
        'streetId': ?_filled(saved.streetId),
        'house': saved.house,
        'houseId': ?_filled(saved.houseId),
        'kladr': ?_filled(saved.kladr),
        'apartment': ?_filled(apt),
        'porch': ?_filled(porch),
        'floor': ?_filled(floor),
      };
    }
    final hit = _hit;
    if (hit != null) {
      return {
        'addressText': apt.isEmpty ? hit.value : '${hit.value}, кв $apt',
        'city': hit.city,
        'cityId': ?_filled(hit.cityKladrId),
        'street': hit.street,
        'streetId': ?_filled(hit.streetKladrId),
        'house': hit.house,
        'houseId': ?_filled(hit.buildingId),
        'kladr': ?_filled(hit.kladrId),
        'apartment': ?_filled(apt),
        'porch': ?_filled(porch),
        'floor': ?_filled(floor),
      };
    }
    final street = _street.text.trim();
    if (street.isEmpty) return const {};
    return {
      'addressText': street,
      'apartment': ?_filled(apt),
      'porch': ?_filled(porch),
      'floor': ?_filled(floor),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingAddresses) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s12),
        child: Center(
          child: SizedBox(
            width: AppSpacing.s16,
            height: AppSpacing.s16,
            child: CircularProgressIndicator(strokeWidth: 1),
          ),
        ),
      );
    }
    final split = splitDelivery(widget.delivery);
    final slots = _slots;
    final showExpress = slots != null && slots.express.isNotEmpty;
    final showDates = slots != null && _addressError == null && !_express;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_addresses.isNotEmpty) ...[
          _addressSelect(),
          if (!_adding && _addressError != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              _addressError!,
              style: AppTextStyles.textS.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
        ],
        if (_adding || _addresses.isEmpty) ...[
          _AnchorMenu(
            open: _hits.isNotEmpty,
            rows: [
              for (final hit in _hits)
                _MenuRow(hit.value, onTap: () => _pickHit(hit)),
            ],
            child: _labeled(
              _street,
              label: AppText.streetLabel,
              hint: AppText.streetHint,
              error: _addressError,
              fieldKey: _addresses.isEmpty ? _key('courier-street') : null,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _labeled(
                _apt,
                label: AppText.apartment,
                hint: AppText.apartment,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: _labeled(
                _entrance,
                label: AppText.entrance,
                hint: AppText.entrance,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: _labeled(
                _floor,
                label: AppText.floorLabel,
                hint: AppText.floorLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        _labeled(
          _comment,
          label: AppText.addressComment,
          hint: AppText.addressComment,
        ),
        if (showExpress) ...[
          const SizedBox(height: AppSpacing.s12),
          _expressRow(slots.express.first),
        ],
        if (_loadingSlots && slots == null) ...[
          const SizedBox(height: AppSpacing.s12),
          const Center(
            child: SizedBox(
              width: AppSpacing.s16,
              height: AppSpacing.s16,
              child: CircularProgressIndicator(strokeWidth: 1),
            ),
          ),
        ],
        if (showDates && !split) ...[
          const SizedBox(height: AppSpacing.s12),
          _dateRow(_singleGroup()),
        ],
        if (split) ...[
          const SizedBox(height: AppSpacing.s12),
          _parcels(activeShipments(widget.delivery).length),
        ],
        if (showDates && split && slots.combined.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Pace(
                  key: const Key('courier-faster'),
                  title: AppText.faster,
                  caption: _fasterCaption(),
                  selected: !_sameDay,
                  onTap: () => setState(() => _sameDay = false),
                ),
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: _Pace(
                  key: const Key('courier-same-day'),
                  title: AppText.sameDay,
                  caption: paceLine(nearestDate(slots.combined)!, 1),
                  selected: _sameDay,
                  onTap: () => setState(() => _sameDay = true),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        ..._blocks(split),
        if (_leftOut().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s24),
          _goods(
            title: AppText.unavailableItems,
            note: AppText.unavailableNote,
            items: _leftOut(),
            shipment: 'unavailable',
            opacity: 0.2,
          ),
        ],
      ],
    );
  }

  List<Widget> _blocks(bool split) {
    if (_addressError != null) {
      return [
        _goods(title: AppText.yourItems, items: _covered(), shipment: 'order'),
      ];
    }
    if (_express && _slots != null && _slots!.express.isNotEmpty) {
      return [
        _goods(
          title: AppText.yourItems,
          items: _covered(),
          shipment: 'express',
        ),
      ];
    }
    if (!split) {
      final group = _singleGroup();
      if (_slots != null && group.slots.isEmpty && _addressError == null) {
        return [
          _goods(
            title: AppText.yourItems,
            items: _covered(),
            shipment: group.code,
            opacity: 0.2,
          ),
        ];
      }
      return [
        _goods(
          title: AppText.yourItems,
          items: _covered(),
          shipment: group.code,
        ),
      ];
    }
    if (_sameDay && _slots != null && _slots!.combined.isNotEmpty) {
      return [
        _goods(
          title: AppText.yourItems,
          items: _covered(),
          shipment: combinedCode,
          slot: _dateRow(CourierGroup(combinedCode, _slots!.combined)),
        ),
      ];
    }
    final groups = _aligned();
    final shipments = activeShipments(widget.delivery);
    return [
      for (var i = 0; i < groups.length; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.s24),
        _shipment(groups[i], shipments, i),
      ],
    ];
  }

  Widget _shipment(
    CourierGroup group,
    List<CheckoutShipment> shipments,
    int index,
  ) {
    final shipment = index < shipments.length ? shipments[index] : null;
    final title = shipment == null
        ? 'Доставка №${index + 1}'
        : shipmentTitle(widget.delivery, shipment, index);
    final items = shipment == null
        ? const <CheckoutItem>[]
        : itemsFor(shipment, widget.items);
    final missing = _slots != null && group.slots.isEmpty;
    return _goods(
      title: title,
      items: items,
      shipment: group.code,
      opacity: missing ? 0.2 : 1,
      note: missing ? AppText.shipmentUnavailable : null,
      noteColor: AppColors.error,
      slot: _slots == null || missing || _express ? null : _dateRow(group),
    );
  }

  Widget _addressSelect() {
    final selected = _selected;
    final text = _adding && selected == null
        ? AppText.addAddress
        : (selected?.name ?? AppText.addAddress);
    return _AnchorMenu(
      open: _open == 'address',
      rows: [
        _MenuRow(AppText.addAddress, onTap: _startNew),
        for (final address in _addresses)
          _MenuRow(
            address.name,
            trailing: AppText.editAddress,
            selected: address.id == selected?.id && !_adding,
            onTap: () => _choose(address),
            onTrailing: () => _edit(address),
          ),
      ],
      child: _Pick(
        key: _key('courier-street'),
        text: text,
        placeholder: selected == null,
        error: !_adding && _addressError != null,
        open: _open == 'address',
        onTap: () => _toggle('address'),
      ),
    );
  }

  Widget _expressRow(CourierSlot slot) {
    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              'assets/icons/delivery_express.svg',
              width: AppSpacing.s24,
              height: AppSpacing.s24,
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppText.expressTitle.toUpperCase(),
                    style: AppTextStyles.textS.copyWith(
                      fontVariations: const [FontVariation.weight(500)],
                    ),
                  ),
                  Text(
                    expressLine(slot),
                    style: AppTextStyles.textS.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            _Switch(
              key: const Key('courier-express'),
              on: _express,
              onTap: () => setState(() {
                _express = !_express;
                if (_express) {
                  _addressError = null;
                } else if (_slots != null && !_slots!.hasRegular) {
                  _addressError = AppText.courierUnavailable;
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateRow(CourierGroup group) {
    final date = _dates[group.code];
    final time = _times[group.code];
    final gap = _stale[group.code];
    final dateError = gap == SlotGap.date || gap == SlotGap.both;
    final timeError =
        gap == SlotGap.time || gap == SlotGap.both || (_asked && time == null);
    return Column(
      key: _key('courier-time-${group.code}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _AnchorMenu(
                open: _open == 'date-${group.code}',
                rows: [
                  for (final day in slotDates(group.slots))
                    _MenuRow(
                      courierDateLabel(day),
                      selected: day == date,
                      onTap: () => setState(() {
                        _dates[group.code] = day;
                        _times.remove(group.code);
                        _stale.remove(group.code);
                        _open = null;
                      }),
                    ),
                ],
                child: _Pick(
                  text: date == null || dateError
                      ? AppText.chooseDate
                      : courierDateLabel(date),
                  placeholder: date == null || dateError,
                  error: dateError,
                  open: _open == 'date-${group.code}',
                  onTap: () => _toggle('date-${group.code}'),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: _AnchorMenu(
                open: _open == 'time-${group.code}' && date != null,
                rows: [
                  if (date != null)
                    for (final slot in timesOn(group.slots, date))
                      _MenuRow(
                        slot.range,
                        trailing: slot.fitting ? null : AppText.noFitting,
                        selected: time != null && slot.sameTime(time),
                        onTap: () => setState(() {
                          _times[group.code] = slot;
                          _stale.remove(group.code);
                          _asked = false;
                          _open = null;
                        }),
                      ),
                ],
                child: _Pick(
                  text: time == null || timeError
                      ? AppText.chooseTime
                      : time.range,
                  placeholder: time == null || timeError,
                  error: timeError,
                  open: _open == 'time-${group.code}',
                  onTap: () {
                    if (date == null) return;
                    _toggle('time-${group.code}');
                  },
                ),
              ),
            ),
          ],
        ),
        if (gap != null) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            slotMessage(gap),
            style: AppTextStyles.textS.copyWith(color: AppColors.error),
          ),
        ] else if (time != null) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            serviceCaption(time),
            style: AppTextStyles.textS.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ],
    );
  }

  Widget _goods({
    required String title,
    required List<CheckoutItem> items,
    required String shipment,
    String? note,
    Color? noteColor,
    double opacity = 1,
    Widget? slot,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: AppTextStyles.textMSemibold),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            note,
            style: AppTextStyles.textS.copyWith(
              color: noteColor ?? AppColors.textSecondary,
            ),
          ),
        ],
        if (slot != null) ...[const SizedBox(height: AppSpacing.s12), slot],
        const SizedBox(height: AppSpacing.s12),
        _Photos(
          items: items,
          shipment: shipment,
          opacity: opacity,
          onTip: widget.onTip,
        ),
      ],
    );
  }

  Widget _labeled(
    TextEditingController controller, {
    required String label,
    required String hint,
    String? error,
    Key? fieldKey,
  }) {
    return KeyedSubtree(
      key: fieldKey,
      child: AppTextField(
        label: controller.text.isEmpty ? null : label,
        hint: hint,
        error: error,
        controller: controller,
      ),
    );
  }

  Widget _parcels(int count) {
    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20,
          vertical: AppSpacing.s16,
        ),
        child: Row(
          children: [
            const _Mark(),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: AppTextStyles.textS,
                  children: [
                    TextSpan(
                      text: parcelsLead(count),
                      style: AppTextStyles.textS.copyWith(
                        fontVariations: const [FontVariation.weight(500)],
                      ),
                    ),
                    const TextSpan(text: AppText.parcelsRest),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggle(String id) => setState(() => _open = _open == id ? null : id);

  void _startNew() {
    _debounce?.cancel();
    _street.clear();
    _apt.clear();
    _entrance.clear();
    _floor.clear();
    _comment.clear();
    _ticket++;
    setState(() {
      _selected = null;
      _adding = true;
      _open = null;
      _slots = null;
      _loadingSlots = false;
      _addressError = null;
      _express = false;
      _sameDay = false;
      _dates.clear();
      _times.clear();
      _stale.clear();
      _fetchedFor = null;
      _hit = null;
      _hits = const [];
    });
  }

  void _choose(CourierAddress address) {
    setState(() {
      _selected = address;
      _adding = false;
      _open = null;
    });
    _street.text = address.streetLine;
    _apt.text = address.apartment;
    _fetch(resetChoices: true);
  }

  void _edit(CourierAddress address) {
    setState(() {
      _selected = address;
      _adding = true;
      _open = null;
    });
    _street.text = address.streetLine;
    _apt.text = address.apartment;
    _fetch(resetChoices: true);
  }

  Future<void> _loadAddresses() async {
    var list = const <CourierAddress>[];
    final load = widget.loadAddresses;
    if (load != null) {
      try {
        list = await load();
      } catch (_) {
        list = const [];
      }
    }
    if (!mounted) return;
    _addresses = list;
    _loadingAddresses = false;
    _adding = list.isEmpty;
    if (list.isNotEmpty) {
      _selected = list.first;
      _street.text = list.first.streetLine;
      _apt.text = list.first.apartment;
    }
    setState(() {});
    if (list.isNotEmpty) await _fetch(resetChoices: true);
  }

  Future<void> _fetch({bool resetChoices = false}) async {
    final body = _body();
    final load = widget.loadIntervals;
    if (body == null || load == null) return;
    final signature = '${body['fullAddress']}|${body['streetId'] ?? ''}';
    final ticket = ++_ticket;
    if (resetChoices || signature != _fetchedFor) {
      _dates.clear();
      _times.clear();
      _stale.clear();
      _asked = false;
      _fetchedFor = signature;
    }
    setState(() => _loadingSlots = true);
    try {
      final data = await load(body);
      if (!mounted || ticket != _ticket) return;
      setState(() => _take(data));
    } catch (_) {
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _loadingSlots = false;
        _addressError = AppText.requestFailed;
      });
    }
  }

  void _take(CourierIntervals data) {
    _slots = data;
    _loadingSlots = false;
    if (!data.hasRegular && data.express.isNotEmpty) _express = true;
    if (data.hasRegular || data.express.isNotEmpty) {
      _addressError = null;
    } else {
      _addressError = AppText.courierUnavailable;
      _express = false;
    }
    if (data.combined.isEmpty) _sameDay = false;
    final groups = [
      ...alignGroups(activeShipments(widget.delivery), data.shipments),
      CourierGroup(combinedCode, data.combined),
    ];
    for (final group in groups) {
      final date = _dates[group.code];
      final time = _times[group.code];
      final gap = slotGap(date: date, time: time, slots: group.slots);
      if (date == null && time == null) {
        final nearest = nearestDate(group.slots);
        if (nearest != null) _dates[group.code] = nearest;
        _stale.remove(group.code);
        continue;
      }
      if (gap == null) {
        _stale.remove(group.code);
        continue;
      }
      _stale[group.code] = gap;
      if (gap == SlotGap.time) {
        _times.remove(group.code);
      } else {
        _dates.remove(group.code);
        _times.remove(group.code);
      }
    }
  }

  Map<String, Object?>? _body() {
    final types = [
      for (final shipment in widget.delivery.shipments)
        if (shipment.code.isNotEmpty) shipment.code,
    ];
    final deliveryTypes = types.isEmpty ? [widget.delivery.code] : types;
    final saved = _selected;
    if (!_adding && saved != null) {
      final city = saved.city.isEmpty ? widget.cityName : saved.city;
      return intervalsBody(
        city: city,
        fullAddress: saved.name,
        deliveryTypes: deliveryTypes,
        street: saved.street,
        streetId: saved.streetId,
        cityId: saved.cityId,
        building: saved.house,
        buildingId: saved.houseId,
      );
    }
    final hit = _hit;
    final shown = _street.text.trim();
    if (hit != null &&
        hit.hasHouse &&
        (shown == hit.streetLine || shown == hit.value)) {
      final apt = _apt.text.trim();
      return intervalsBody(
        city: hit.city.isEmpty ? widget.cityName : hit.city,
        fullAddress: apt.isEmpty ? hit.value : '${hit.value}, кв $apt',
        deliveryTypes: deliveryTypes,
        street: hit.street,
        streetId: hit.streetKladrId,
        cityId: hit.cityKladrId,
        building: hit.house,
        buildingId: hit.buildingId,
      );
    }
    final parsed = splitStreetLine(_street.text);
    if (parsed == null) return null;
    final same = saved != null && _street.text.trim() == saved.streetLine;
    final city = same && saved.city.isNotEmpty ? saved.city : widget.cityName;
    return intervalsBody(
      city: city,
      fullAddress: composeAddress(
        city: city,
        street: parsed.street,
        house: parsed.house,
        apartment: _apt.text,
      ),
      deliveryTypes: deliveryTypes,
      street: same ? saved.street : parsed.street,
      streetId: same ? saved.streetId : null,
      cityId: same ? saved.cityId : null,
      building: same ? saved.house : parsed.house,
      buildingId: same ? saved.houseId : null,
    );
  }

  List<CourierGroup> _choiceGroups() {
    final slots = _slots;
    if (slots == null) return const [];
    if (_sameDay && slots.combined.isNotEmpty) {
      return [CourierGroup(combinedCode, slots.combined)];
    }
    return _aligned();
  }

  List<CourierGroup> _aligned() {
    final slots = _slots;
    if (slots == null) return const [];
    return alignGroups(activeShipments(widget.delivery), slots.shipments);
  }

  CourierGroup _singleGroup() {
    final groups = _aligned();
    if (groups.isEmpty) return CourierGroup(widget.delivery.code, const []);
    return groups.first;
  }

  String _fasterCaption() {
    final dates = [
      for (final group in _aligned())
        if (nearestDate(group.slots) != null) nearestDate(group.slots)!,
    ]..sort();
    if (dates.isEmpty) return '';
    return paceLine(dates.first, activeShipments(widget.delivery).length);
  }

  List<CheckoutItem> _covered() {
    final seen = <int>{};
    final result = <CheckoutItem>[];
    for (final shipment in activeShipments(widget.delivery)) {
      for (final item in itemsFor(shipment, widget.items)) {
        if (seen.add(item.productId)) result.add(item);
      }
    }
    if (result.isEmpty) {
      return [
        for (final item in widget.items)
          if (item.canBuy) item,
      ];
    }
    return result;
  }

  List<CheckoutItem> _leftOut() {
    return [
      ...courierLeftOut(widget.delivery, widget.items),
      ...widget.unavailable,
    ];
  }

  void _pickHit(AddressHit hit) {
    _debounce?.cancel();
    _applyingHit = true;
    _hit = hit;
    _hits = const [];
    _street.text = hit.value;
    _applyingHit = false;
    setState(() {});
    if (hit.hasHouse) _fetch(resetChoices: true);
  }

  void _onStreet() {
    if (_applyingHit) {
      _rebuild();
      return;
    }
    _hit = null;
    _hits = const [];
    _rebuild();
    if (!_adding && _addresses.isNotEmpty) return;
    _debounce?.cancel();
    if (_street.text.trim().length < 3) return;
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _lookup();
    });
  }

  void _onApartment() {
    if (_applyingHit) {
      _rebuild();
      return;
    }
    _rebuild();
    if (!_adding && _addresses.isNotEmpty) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted || _body() == null) return;
      _fetch();
    });
  }

  Future<void> _lookup() async {
    final text = _street.text;
    final suggest = widget.suggest;
    var hits = const <AddressHit>[];
    if (suggest != null) {
      try {
        hits = await suggest(dadataQuery(widget.cityName, text));
      } catch (_) {
        hits = const [];
      }
      if (!mounted || _street.text != text) return;
      setState(() => _hits = hits);
    }
    if (hits.isNotEmpty) return;
    if (splitStreetLine(text) == null) {
      setState(() {
        _slots = null;
        _addressError = null;
        _loadingSlots = false;
      });
      return;
    }
    _fetch(resetChoices: true);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  GlobalKey _key(String code) {
    final external = widget.keyFor;
    if (external != null) return external(code);
    return _owned.putIfAbsent(code, GlobalKey.new);
  }
}

String _codes(CheckoutDelivery delivery) =>
    delivery.shipments.map((shipment) => shipment.code).join('|');

class _Pick extends StatelessWidget {
  const _Pick({
    super.key,
    required this.text,
    required this.placeholder,
    required this.error,
    required this.open,
    required this.onTap,
  });

  final String text;
  final bool placeholder;
  final bool error;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = error
        ? AppColors.error
        : placeholder
        ? AppColors.textPrimaryDisabled
        : AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: error
              ? AppColors.backgroundError
              : open
              ? AppColors.backgroundSecondary
              : AppColors.backgroundBase,
          border: Border(
            bottom: BorderSide(
              color: error ? AppColors.error : AppColors.controlSecondary,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textS.copyWith(color: color),
                ),
              ),
              Transform.rotate(
                angle: open ? 3.1416 : 0,
                child: SvgPicture.asset(
                  'assets/icons/select_chevron.svg',
                  width: AppSpacing.s16,
                  height: AppSpacing.s16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow {
  const _MenuRow(
    this.title, {
    required this.onTap,
    this.trailing,
    this.selected = false,
    this.onTrailing,
  });

  final String title;
  final String? trailing;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onTrailing;
}

/// Menu painted over the blocks below the field, only as wide as its text.
class _AnchorMenu extends StatefulWidget {
  const _AnchorMenu({
    required this.open,
    required this.rows,
    required this.child,
  });

  final bool open;
  final List<_MenuRow> rows;
  final Widget child;

  @override
  State<_AnchorMenu> createState() => _AnchorMenuState();
}

class _AnchorMenuState extends State<_AnchorMenu> {
  final _link = LayerLink();
  final _target = GlobalKey();
  final _portal = OverlayPortalController();
  var _queued = false;
  var _width = 0.0;

  @override
  void didUpdateWidget(_AnchorMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open != oldWidget.open) _sync();
  }

  void _sync() {
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!mounted) return;
      final box = _target.currentContext?.findRenderObject();
      if (box is RenderBox && box.hasSize) _width = box.size.width;
      if (widget.open && _width > 0) {
        _portal.show();
      } else {
        _portal.hide();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) {
        return CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.bottomLeft,
          followerAnchor: Alignment.topLeft,
          showWhenUnlinked: false,
          child: UnconstrainedBox(
            alignment: Alignment.topLeft,
            child: _Menu(rows: widget.rows, width: _width),
          ),
        );
      },
      child: CompositedTransformTarget(
        link: _link,
        child: KeyedSubtree(key: _target, child: widget.child),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.rows, required this.width});

  final List<_MenuRow> rows;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 240),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.backgroundBase,
            boxShadow: AppShadows.bottom,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
            children: [
              for (final row in rows)
                ColoredBox(
                  color: row.selected
                      ? AppColors.backgroundSecondary
                      : AppColors.backgroundBase,
                  child: GestureDetector(
                    onTap: row.onTap,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              row.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.textS,
                            ),
                          ),
                          if (row.trailing != null) ...[
                            const SizedBox(width: AppSpacing.s4),
                            GestureDetector(
                              onTap: row.onTrailing ?? row.onTap,
                              child: Text(
                                row.trailing!.toUpperCase(),
                                style: AppTextStyles.caption,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pace extends StatelessWidget {
  const _Pace({
    super.key,
    required this.title,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: selected
                ? AppColors.controlPrimary
                : AppColors.controlBorder,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: AppTextStyles.textS.copyWith(
                  fontVariations: const [FontVariation.weight(500)],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                caption,
                style: AppTextStyles.textS.copyWith(
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.s24,
      height: AppSpacing.s24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.textPrimary),
      ),
      child: const Text('i', style: AppTextStyles.textM),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({super.key, required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 30,
        height: AppSpacing.s16,
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: on ? AppColors.controlPrimary : AppColors.textSecondary,
          borderRadius: BorderRadius.circular(AppRadius.tabBar),
        ),
        child: Container(
          width: AppSpacing.s16,
          height: AppSpacing.s12,
          decoration: BoxDecoration(
            color: AppColors.backgroundBase,
            borderRadius: BorderRadius.circular(AppRadius.tabBar),
          ),
        ),
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({
    required this.items,
    required this.shipment,
    required this.opacity,
    required this.onTip,
  });

  final List<CheckoutItem> items;
  final String shipment;
  final double opacity;
  final void Function(BuildContext anchor, String key, String size)? onTip;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      children: [
        for (final item in items)
          GestureDetector(
            onTap: item.size.isEmpty || onTip == null
                ? null
                : () =>
                      onTip!(context, '$shipment-${item.productId}', item.size),
            child: SizedBox(
              width: AppSpacing.checkoutThumbW,
              height: AppSpacing.checkoutThumbH,
              child: Opacity(
                opacity: opacity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _photo(item.picture),
                    if (item.quantity > 1)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: ColoredBox(
                          color: AppColors.backgroundSecondary,
                          child: SizedBox(
                            width: AppSpacing.s16,
                            child: Text(
                              '${item.quantity}',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.textS.copyWith(
                                fontVariations: const [
                                  FontVariation.weight(600),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _photo(String url) {
    if (url.isEmpty) {
      return const ColoredBox(color: AppColors.backgroundSecondary);
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          const ColoredBox(color: AppColors.backgroundSecondary),
    );
  }
}
