import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../web_pages.dart';
import 'basket.dart';

final basketProvider = AsyncNotifierProvider<BasketController, BasketView>(
  BasketController.new,
  retry: (count, error) => null,
);

/// Navbar count. Loaded at startup and again after login or logout.
/// The cart screen is the only reader of [basketProvider].
final smallBasketProvider =
    AsyncNotifierProvider<SmallBasketController, SmallBasket>(
      SmallBasketController.new,
      retry: (count, error) => null,
    );

final basketCountProvider = Provider<int>((ref) {
  return ref
      .watch(smallBasketProvider)
      .maybeWhen(data: (basket) => basket.count, orElse: () => 0);
});

/// How long the added-to-cart and cart-open tips stay up.
const cartTipHold = Duration(seconds: 3);

/// Message under the cart icon after a successful add. Cleared on its own.
final cartHintProvider = NotifierProvider<CartHint, String?>(CartHint.new);

/// [already] is true when that offer was in `productsIds` before the add.
String cartAddedLabel(bool already) =>
    already ? AppText.alreadyInCart : AppText.addedInCart;

class CartHint extends Notifier<String?> {
  Timer? _timer;

  @override
  String? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(String message) {
    _timer?.cancel();
    state = message;
    _timer = Timer(cartTipHold, () {
      state = null;
    });
  }
}

/// Offer ids already in the cart. `GET /api/basket/small` → `productsIds`.
final cartOfferIdsProvider = Provider<List<int>>((ref) {
  return ref.watch(
    smallBasketProvider.select(
      (state) => state.value?.productIds ?? const <int>[],
    ),
  );
});

/// True only while `POST /api/basket/sync` is on the wire, not during the wait.
final basketSyncingProvider = NotifierProvider<BasketSyncFlag, bool>(
  BasketSyncFlag.new,
);

class BasketSyncFlag extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool busy) {
    if (state == busy) return;
    state = busy;
  }
}

/// The server does not remember a promo code. Every basket and checkout
/// request carries this one. Empty means none.
final promoCodeProvider = NotifierProvider<PromoCode, String>(PromoCode.new);

class PromoCode extends Notifier<String> {
  @override
  String build() => '';

  void set(String code) {
    state = code;
  }
}

/// A rejected code must not go out with the next request.
BasketView _readBasket(Ref ref, Object? data) {
  final view = readBasket(data);
  if (view.promoError != null) ref.read(promoCodeProvider.notifier).set('');
  return view;
}

class SmallBasketController extends AsyncNotifier<SmallBasket> {
  var _token = 0;

  @override
  Future<SmallBasket> build() async {
    final token = _token;
    final session = ref.read(apiSessionProvider);
    final refresh = _refresh;
    session.whenAuthorized(refresh);
    session.whenLoggedOut(refresh);
    ref.onDispose(() {
      session.dropAuthorized(refresh);
      session.dropLoggedOut(refresh);
    });
    try {
      final basket = await _load();
      // An add that landed while this request was in flight keeps its count.
      if (token != _token && state.hasValue) return state.value!;
      return basket;
    } on DioException {
      if (token != _token && state.hasValue) return state.value!;
      rethrow;
    }
  }

  /// Pull-to-refresh. A failed call keeps the last badge.
  Future<void> reload() async {
    final token = ++_token;
    try {
      final next = await _load();
      if (!ref.mounted || token != _token) return;
      state = AsyncData(next);
    } on DioException {
      // The badge keeps the last count.
    }
    if (!ref.mounted || token != _token) return;
    if (ref.read(basketProvider.exists)) {
      await ref.read(basketProvider.notifier).reload();
    }
  }

  /// `POST /api/basket/add` already returns the basket, so the badge
  /// changes without `GET /api/basket/full`.
  Future<void> add(int productId) async {
    final already = state.value?.productIds.contains(productId) ?? false;
    final dio = ref.read(dioProvider);
    final code = ref.read(promoCodeProvider);
    try {
      final response = await dio.post<Object>(
        '/api/basket/add',
        data: {'productId': productId, 'quantity': 1},
        queryParameters: {if (code.isNotEmpty) 'promoCode': code},
      );
      final view = _readBasket(ref, response.data);
      adopt(view);
      if (ref.read(basketProvider.exists)) {
        ref.read(basketProvider.notifier).replace(view);
      }
      ref.read(cartHintProvider.notifier).show(cartAddedLabel(already));
    } on DioException catch (error) {
      final current = state.value ?? const SmallBasket();
      state = AsyncData(current.copy(notice: apiFailure(error).message));
    }
  }

  void adopt(BasketView view) {
    final ids = [for (final line in view.lines) line.productId];
    final current = state.value;
    if (current != null &&
        current.notice == null &&
        current.count == ids.length &&
        _sameIds(current.productIds, ids)) {
      return;
    }
    _token++;
    state = AsyncData(SmallBasket(count: ids.length, productIds: ids));
  }

  Future<void> _refresh() async {
    if (!ref.mounted) return;
    ref.invalidateSelf();
  }

  Future<SmallBasket> _load() async {
    final response = await ref
        .read(dioProvider)
        .get<Object>('/api/basket/small');
    return readSmallBasket(response.data);
  }
}

class BasketController extends AsyncNotifier<BasketView> {
  Timer? _timer;
  Future<void>? _flight;
  var _pending = <int, BasketEdit>{};
  BasketView? _base;
  var _generation = 0;
  var _syncing = 0;

  @override
  Future<BasketView> build() {
    _timer?.cancel();
    _pending = {};
    _base = null;
    _generation++;
    ref.onDispose(() => _timer?.cancel());
    return _load();
  }

  void setQuantity(int basketId, int quantity) {
    _queue(basketId, quantity: quantity);
  }

  void remove(int basketId) {
    _queue(basketId, delete: true);
  }

  void setSelected(int basketId, bool selected) {
    _queue(basketId, selected: selected);
  }

  void selectAll(bool selected) {
    final base = _base ?? state.value;
    if (base == null) return;
    _base ??= base;
    for (final line in base.lines) {
      if (_pending[line.basketId]?.delete == true) continue;
      _pending = stageEdit(
        _pending,
        basketId: line.basketId,
        selected: selected,
      );
    }
    _show(applyEdits(_base!, _pending));
    _arm();
  }

  /// Pull-to-refresh. Pending edits are sent first. A failed load keeps the list.
  Future<void> reload() async {
    if (_pending.isNotEmpty || _flight != null) {
      await flush();
      return;
    }
    try {
      final next = await _load();
      if (!ref.mounted) return;
      _show(adoptSelection(next, state.value));
    } on DioException {
      // The list stays. The badge was already refreshed on its own.
    }
  }

  /// Skips the debounce and returns once the server holds every edit.
  Future<void> flush() async {
    while (_pending.isNotEmpty || _flight != null) {
      _timer?.cancel();
      _kick();
      await _flight;
    }
  }

  /// Keeps an open cart in step with an add that did not go through this
  /// controller. A load still in flight is dropped and started again.
  void replace(BasketView next) {
    if (!state.hasValue) {
      ref.invalidateSelf();
      return;
    }
    final merged = adoptSelection(next, state.value);
    _base = _pending.isEmpty ? null : merged;
    _show(_pending.isEmpty ? merged : applyEdits(merged, _pending));
  }

  void note(String message) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copy(notice: message));
  }

  Future<void> applyPromo(String code) async {
    ref.read(promoCodeProvider.notifier).set(code);
    _timer?.cancel();
    final items = _pending;
    _pending = {};
    _base = null;
    final flight = _flight;
    if (flight != null) await flight;
    _sync(true);
    try {
      await _run((dio) async {
        final response = await dio.post<Object>(
          '/api/basket/sync',
          data: _syncBody(items, code),
        );
        return _readBasket(ref, response.data);
      });
    } finally {
      _sync(false);
    }
  }

  void _queue(
    int basketId, {
    int? quantity,
    bool? selected,
    bool delete = false,
  }) {
    final current = state.value;
    if (current == null) return;
    _base ??= current;
    _pending = stageEdit(
      _pending,
      basketId: basketId,
      quantity: quantity,
      selected: selected,
      delete: delete,
    );
    _show(applyEdits(_base!, _pending));
    _arm();
  }

  void _show(BasketView view) {
    state = AsyncData(view);
    if (!ref.read(smallBasketProvider.exists)) return;
    ref.read(smallBasketProvider.notifier).adopt(view);
  }

  void _arm() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), _kick);
  }

  /// One sync at a time. Edits made while it is on the wire stay pending and
  /// leave together after this response is applied.
  void _kick() {
    if (_flight != null || _pending.isEmpty) return;
    final generation = _generation;
    _flight = _flush(generation).whenComplete(() {
      _flight = null;
      if (generation != _generation || _pending.isEmpty) return;
      _arm();
    });
  }

  Future<void> _flush(int generation) async {
    final items = _pending;
    final promo = ref.read(promoCodeProvider);
    _pending = {};
    final dio = ref.read(dioProvider);
    _sync(true);
    try {
      final response = await dio.post<Object>(
        '/api/basket/sync',
        data: _syncBody(items, promo),
      );
      if (generation != _generation) return;
      final next = adoptSelection(_readBasket(ref, response.data), state.value);
      _base = _pending.isEmpty ? null : next;
      _show(_pending.isEmpty ? next : applyEdits(next, _pending));
    } on DioException catch (error) {
      if (generation != _generation) return;
      final newer = _pending;
      _pending = {};
      final failure = apiFailure(error);
      try {
        final fresh = await _load();
        if (generation != _generation) return;
        _base = newer.isEmpty ? null : fresh;
        _pending = newer;
        final painted = newer.isEmpty ? fresh : applyEdits(fresh, newer);
        _show(painted.copy(notice: failure.message));
      } on DioException {
        final current = state.value;
        if (current != null) {
          state = AsyncData(current.copy(notice: failure.message));
        }
      }
    } finally {
      _sync(false);
    }
  }

  void _sync(bool start) {
    _syncing += start ? 1 : -1;
    if (_syncing < 0) _syncing = 0;
    if (!ref.mounted) return;
    ref.read(basketSyncingProvider.notifier).set(_syncing > 0);
  }

  Future<BasketView> _load() async {
    final dio = ref.read(dioProvider);
    try {
      final code = ref.read(promoCodeProvider);
      final response = await dio.get<Object>(
        '/api/basket/full',
        queryParameters: {if (code.isNotEmpty) 'promoCode': code},
      );
      return _readBasket(ref, response.data);
    } on DioException catch (error) {
      throw apiFailure(error);
    }
  }

  Future<void> _run(Future<BasketView> Function(Dio dio) action) async {
    final dio = ref.read(dioProvider);
    try {
      final next = adoptSelection(await action(dio), state.value);
      _base = _pending.isEmpty ? null : next;
      _show(_pending.isEmpty ? next : applyEdits(next, _pending));
      if (_pending.isNotEmpty) _arm();
    } on DioException catch (error) {
      final current = state.value;
      final failure = apiFailure(error);
      if (current == null) {
        state = AsyncError(failure, StackTrace.current);
      } else {
        state = AsyncData(current.copy(notice: failure.message));
      }
    }
  }
}

Map<String, Object?> _syncBody(Map<int, BasketEdit> items, String? promo) {
  return {
    'items': [
      for (final entry in items.entries)
        {
          'basketId': entry.key,
          if (entry.value.selected != null) 'selected': entry.value.selected,
          if (entry.value.quantity != null) 'quantity': entry.value.quantity,
          if (entry.value.delete) 'delete': true,
        },
    ],
    'promoCode': promo != null && promo.isNotEmpty ? promo : null,
  };
}

bool _sameIds(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
