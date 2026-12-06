import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../app_config.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../web_pages.dart';
import '../cart/basket_controller.dart' show promoCodeProvider;
import '../profile/personal_controller.dart';
import 'checkout.dart';
import 'courier.dart';
import 'pickup_points.dart';

final checkoutStoreProvider = Provider<CheckoutStore>((ref) => CheckoutStore());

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

// Not the app Dio: DaData must never see session cookies or tokens.
final _dadata = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ),
);

final checkoutProvider =
    AsyncNotifierProvider.autoDispose<CheckoutController, CheckoutState>(
      CheckoutController.new,
      retry: (count, error) => null,
    );

class CheckoutState {
  const CheckoutState({
    required this.data,
    required this.draft,
    this.saved = const [],
    this.showPickupError = false,
    this.refreshing = false,
    this.notice,
  });

  final CheckoutData data;
  final CheckoutDraft draft;
  final List<SavedPoint> saved;
  final bool showPickupError;

  /// `POST /api/cart` is in flight after a choice or a city change.
  final bool refreshing;
  final String? notice;

  CheckoutState copy({
    CheckoutData? data,
    CheckoutDraft? draft,
    List<SavedPoint>? saved,
    bool? showPickupError,
    bool? refreshing,
    String? notice,
    bool keepNotice = true,
  }) {
    return CheckoutState(
      data: data ?? this.data,
      draft: draft ?? this.draft,
      saved: saved ?? this.saved,
      showPickupError: showPickupError ?? this.showPickupError,
      refreshing: refreshing ?? this.refreshing,
      notice: keepNotice ? (notice ?? this.notice) : notice,
    );
  }
}

class CheckoutController extends AsyncNotifier<CheckoutState> {
  var _ticket = 0;

  /// One list per shipment. Dropped on a city change; leaving checkout
  /// disposes this notifier.
  final _points = <String, Future<List<PickupGroup>>>{};

  @override
  Future<CheckoutState> build() async {
    ref.listen(cityProvider.select((city) => city.id), (previous, next) {
      if (previous == null || previous == next) return;
      _points.clear();
      final current = state.value;
      if (current == null) return;
      // Points and warehouses belong to the old city.
      final draft = current.draft.copy(points: const {}, warehouses: const {});
      state = AsyncData(
        current.copy(draft: draft, saved: const [], refreshing: true),
      );
      ref.read(checkoutStoreProvider).write(const []);
      _reload(draft);
    });
    final saved = await ref.read(checkoutStoreProvider).read();
    final draft = CheckoutDraft(
      promoCode: ref.read(promoCodeProvider),
      deliveryCode: saved.isEmpty ? null : saved.first.deliveryCode,
      points: {for (final point in saved) point.shipmentCode: point.id},
      warehouses: _warehouses(saved),
    );
    final data = await _withProfile(await _fetch(draft, null));
    final next = adoptDraft(draft, data);
    ref.read(promoCodeProvider.notifier).set(next.promoCode);
    return CheckoutState(data: data, draft: next, saved: saved);
  }

  Future<void> selectDelivery(String code) async {
    final current = state.value;
    if (current == null || current.draft.deliveryCode == code) return;
    var draft = current.draft.copy(
      deliveryCode: code,
      points: const {},
      warehouses: const {},
    );
    if (current.saved.isNotEmpty && code == current.saved.first.deliveryCode) {
      draft = draft.copy(
        points: {
          for (final point in current.saved) point.shipmentCode: point.id,
        },
        warehouses: _warehouses(current.saved),
      );
    }
    if (code == 'pickup' && draft.paymentCode == 'cash') {
      final next = _otherThanCash(current.data);
      draft = draft.copy(
        paymentCode: next?.code,
        cardId: next?.cardId,
        keepCard: false,
      );
    }
    state = AsyncData(
      current.copy(
        draft: draft,
        showPickupError: false,
        refreshing: true,
        keepNotice: false,
      ),
    );
    await _reload(draft);
  }

  Future<void> selectPayment(CheckoutPayment payment) async {
    final current = state.value;
    if (current == null) return;
    final delivery = chosenDelivery(current.data, current.draft);
    if (!paymentEnabled(payment, cashBlocked: blocksCash(delivery))) return;
    final draft = current.draft.copy(
      paymentCode: payment.code,
      cardId: payment.cardId,
      keepCard: false,
    );
    state = AsyncData(
      current.copy(draft: draft, refreshing: true, keepNotice: false),
    );
    await _reload(draft);
  }

  void toggleSaveCard(bool value) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copy(draft: current.draft.copy(saveCard: value)));
  }

  Future<void> applyPromo(String code) async {
    final current = state.value;
    if (current == null) return;
    final draft = current.draft.copy(promoCode: code.trim());
    state = AsyncData(
      current.copy(draft: draft, refreshing: true, keepNotice: false),
    );
    await _reload(draft);
  }

  Future<void> choosePoint(SavedPoint point, {String? pickupType}) async {
    final current = state.value;
    if (current == null) return;
    final shareStore = oneStore(current.data, point.deliveryCode);
    final saved = rememberPoint(current.saved, point, shareStore: shareStore);
    await ref.read(checkoutStoreProvider).write(saved);
    final draft = current.draft.copy(
      deliveryCode: point.deliveryCode,
      points: rememberChoice(
        current.draft.points,
        point,
        point.id,
        shareStore: shareStore,
      ),
      warehouses: rememberChoice(
        current.draft.warehouses,
        point,
        point.dispatchWarehouse,
        shareStore: shareStore,
      ),
    );
    state = AsyncData(
      current.copy(
        draft: draft,
        saved: saved,
        showPickupError: false,
        refreshing: true,
        keepNotice: false,
      ),
    );
    final deliveryId = chosenDelivery(current.data, draft)?.id;
    // Detail and cart together. A second cart follows only when the warehouse
    // arrives with the detail and was not already on the list item.
    final detailFuture = deliveryId == null
        ? Future<PickupDetail?>.value(null)
        : _loadDetail(deliveryId, point, pickupType);
    await _reload(draft);
    final detail = await detailFuture;
    if (!ref.mounted || detail == null) return;
    final latest = state.value;
    if (latest == null || latest.draft.points[point.shipmentCode] != point.id) {
      return;
    }
    final nextPoint = pointWithDetail(point, detail);
    final nextSaved = rememberPoint(
      latest.saved,
      nextPoint,
      shareStore: shareStore,
    );
    await ref.read(checkoutStoreProvider).write(nextSaved);
    final nextDraft = latest.draft.copy(
      deliveryCode: point.deliveryCode,
      points: rememberChoice(
        latest.draft.points,
        nextPoint,
        nextPoint.id,
        shareStore: shareStore,
      ),
      warehouses: rememberChoice(
        latest.draft.warehouses,
        nextPoint,
        nextPoint.dispatchWarehouse,
        shareStore: shareStore,
      ),
    );
    state = AsyncData(latest.copy(draft: nextDraft, saved: nextSaved));
    final warehouse = nextDraft.warehouses[point.shipmentCode];
    if ((warehouse ?? '').isNotEmpty &&
        warehouse != draft.warehouses[point.shipmentCode]) {
      await _reload(nextDraft);
    }
  }

  /// Pull-to-refresh. The chosen delivery and point stay; prices are loaded again.
  Future<void> reload() {
    _points.clear();
    final current = state.value;
    if (current == null) return Future.value();
    return _reload(current.draft);
  }

  /// Returns the shipment that still needs a point, and reveals the error.
  /// `null` means the form can continue.
  String? markMissing() {
    final current = state.value;
    if (current == null) return null;
    final code = firstMissing(current.data, current.draft);
    if (code == null) return null;
    state = AsyncData(current.copy(showPickupError: true, keepNotice: false));
    return code;
  }

  Future<List<PlacedOrder>> place(Map<String, Object?> body) async {
    final dio = ref.read(dioProvider);
    try {
      final response = await dio.post<Object>('/api/order', data: body);
      final orders = readPlacedOrders(response.data);
      if (orders.isEmpty) throw const ApiException(AppText.requestFailed);
      return orders;
    } on DioException catch (error) {
      throw apiFailure(error);
    }
  }

  Future<List<PickupGroup>> loadPoints(
    int deliveryId,
    String shipmentCode, {
    required List<CheckoutItem> items,
    required bool store,
  }) {
    final key = '$deliveryId|$shipmentCode';
    final cached = _points[key];
    if (cached != null) return cached;
    late final Future<List<PickupGroup>> future;
    future = _readPoints(deliveryId, shipmentCode, items: items, store: store)
        .onError((Object error, StackTrace stack) {
          if (identical(_points[key], future)) {
            _points.remove(key);
          }
          Error.throwWithStackTrace(error, stack);
        });
    _points[key] = future;
    return future;
  }

  Future<List<PickupGroup>> _readPoints(
    int deliveryId,
    String shipmentCode, {
    required List<CheckoutItem> items,
    required bool store,
  }) async {
    final dio = ref.read(dioProvider);
    try {
      final response = await dio.get<Object>(
        '/api/delivery/pickup-points/$deliveryId',
        queryParameters: {
          'shipmentDeliveryCode': shipmentCode,
          'myCard': 'false',
        },
      );
      return readPickupGroups(
        response.data,
        items: [
          for (final item in items)
            PickupStockItem('${item.productId}', item.picture),
        ],
        store: store,
        shipmentCode: shipmentCode,
      );
    } on DioException catch (error) {
      throw apiFailure(error);
    }
  }

  Future<PickupDetail?> _loadDetail(
    int deliveryId,
    SavedPoint point,
    String? pickupType,
  ) async {
    final dio = ref.read(dioProvider);
    try {
      final response = await dio.get<Object>(
        '/api/delivery/pickup-point/$deliveryId/${point.id}',
        queryParameters: {
          'shipmentDeliveryCode': point.shipmentCode,
          'myCard': 'false',
          if (pickupType != null && pickupType.isNotEmpty)
            'pickupPointType': pickupType,
        },
      );
      return readPickupDetail(response.data);
    } on DioException {
      return null;
    }
  }

  Future<void> _reload(CheckoutDraft draft) async {
    final ticket = ++_ticket;
    final previous = state.value;
    if (previous != null && !previous.refreshing) {
      state = AsyncData(previous.copy(draft: draft, refreshing: true));
    }
    try {
      final data = await _withProfile(await _fetch(draft, previous?.data));
      if (!ref.mounted || ticket != _ticket) return;
      final next = adoptDraft(draft, data);
      ref.read(promoCodeProvider.notifier).set(next.promoCode);
      state = AsyncData(
        CheckoutState(
          data: data,
          draft: next,
          saved: previous?.saved ?? const [],
        ),
      );
    } on Object catch (error) {
      if (!ref.mounted || ticket != _ticket) return;
      final failure = error is ApiException
          ? error
          : const ApiException(AppText.requestFailed);
      if (previous == null) {
        state = AsyncError(failure, StackTrace.current);
        return;
      }
      state = AsyncData(
        previous.copy(refreshing: false, notice: failure.message),
      );
    }
  }

  Future<CheckoutData> _withProfile(CheckoutData data) async {
    await ref.read(sessionUserProvider.future);
    final user = await ref.read(apiSessionProvider).readUser();
    if (user == null) return data;
    try {
      final profile = draftFromUser(user);
      final phone = profile.phoneDigits.isEmpty
          ? ''
          : formatUpdatePhone(profile.phoneDigits);
      return data.withUser(
        CheckoutUser(
          name: joinFullName(profile.name, profile.lastName),
          email: profile.email,
          phone: phone,
          mailing: data.user.mailing,
        ),
      );
    } on Object {
      return data;
    }
  }

  Future<List<CourierAddress>> loadAddresses() async {
    final dio = ref.read(dioProvider);
    try {
      final response = await dio.get<Object>(
        '/api/account/profile',
        queryParameters: {'filter': 'true'},
      );
      return readCourierAddresses(response.data);
    } on DioException {
      return const [];
    }
  }

  Future<List<AddressHit>> suggestAddress({
    required String query,
    required String cityKladrId,
    required String region,
  }) async {
    final key = AppConfig.dadataApiKey;
    final text = query.trim();
    if (key.isEmpty || text.isEmpty) return const [];
    try {
      final response = await _dadata.post<Object>(
        'https://suggestions.dadata.ru/suggestions/api/4_1/rs/suggest/address',
        data: dadataBody(query: text, cityKladrId: cityKladrId, region: region),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Token $key',
          },
        ),
      );
      return readAddressHits(response.data);
    } on DioException {
      return const [];
    }
  }

  Future<CourierIntervals> loadIntervals(Map<String, Object?> body) async {
    final dio = ref.read(dioProvider);
    try {
      final response = await dio.post<Object>(
        '/api/delivery/intervals',
        queryParameters: {'myCard': 'false'},
        data: body,
      );
      return readCourierIntervals(response.data);
    } on DioException catch (error) {
      throw apiFailure(error);
    }
  }

  Future<CheckoutData> _fetch(CheckoutDraft draft, CheckoutData? known) async {
    final dio = ref.read(dioProvider);
    try {
      final response = await dio.post<Object>(
        '/api/cart',
        data: checkoutRequest(
          promoCode: draft.promoCode,
          deliveryCode: draft.deliveryCode,
          shipments: outgoingShipments(draft, known),
          points: draft.points,
          warehouses: draft.warehouses,
          paymentCode: draft.paymentCode,
          cardId: draft.cardId,
        ),
      );
      return readCheckout(response.data);
    } on DioException catch (error) {
      throw apiFailure(error);
    }
  }
}

Map<String, String> _warehouses(List<SavedPoint> points) {
  return {
    for (final point in points)
      if ((point.dispatchWarehouse ?? '').isNotEmpty)
        point.shipmentCode: point.dispatchWarehouse!,
  };
}

CheckoutPayment? _otherThanCash(CheckoutData data) {
  for (final payment in data.payments) {
    if (payment.code == 'cash' || !payment.active) continue;
    return payment;
  }
  return null;
}
