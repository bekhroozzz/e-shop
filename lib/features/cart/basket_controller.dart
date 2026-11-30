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

final basketCountProvider = Provider<int>((ref) {
  return ref
      .watch(basketProvider)
      .maybeWhen(data: (basket) => basket.count, orElse: () => 0);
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

class BasketController extends AsyncNotifier<BasketView> {
  Timer? _timer;
  var _pending = <int, BasketEdit>{};
  BasketView? _base;
  var _generation = 0;
  var _request = 0;
  var _syncing = 0;

  @override
  Future<BasketView> build() {
    _timer?.cancel();
    _pending = {};
    _base = null;
    _generation++;
    _request++;
    ref.onDispose(() => _timer?.cancel());
    return _load();
  }

  Future<void> add(int productId) => _run((dio) async {
    final response = await dio.post<Object>(
      '/api/basket/add',
      data: {'productId': productId, 'quantity': 1},
    );
    return readBasket(response.data);
  });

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
    state = AsyncData(applyEdits(_base!, _pending));
    _arm();
  }

  void note(String message) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copy(notice: message));
  }

  Future<void> applyPromo(String code) async {
    _timer?.cancel();
    final items = _pending;
    _pending = {};
    _base = null;
    _sync(true);
    try {
      await _run((dio) async {
        final response = await dio.post<Object>(
          '/api/basket/sync',
          data: _syncBody(items, code),
        );
        return readBasket(response.data);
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
    state = AsyncData(applyEdits(_base!, _pending));
    _arm();
  }

  void _arm() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), _flush);
  }

  Future<void> _flush() async {
    if (_pending.isEmpty) return;
    final generation = _generation;
    final request = ++_request;
    final items = _pending;
    final promo = _base?.promoCode ?? state.value?.promoCode;
    _pending = {};
    final dio = ref.read(dioProvider);
    _sync(true);
    try {
      final response = await dio.post<Object>(
        '/api/basket/sync',
        data: _syncBody(items, promo),
      );
      if (generation != _generation || request != _request) return;
      final next = adoptSelection(readBasket(response.data), state.value);
      _base = _pending.isEmpty ? null : next;
      state = AsyncData(_pending.isEmpty ? next : applyEdits(next, _pending));
      if (_pending.isNotEmpty) _arm();
    } on DioException catch (error) {
      if (generation != _generation || request != _request) return;
      final newer = _pending;
      _pending = {};
      final failure = _error(error);
      try {
        final fresh = await _load();
        if (generation != _generation || request != _request) return;
        _base = newer.isEmpty ? null : fresh;
        _pending = newer;
        final painted = newer.isEmpty ? fresh : applyEdits(fresh, newer);
        state = AsyncData(painted.copy(notice: failure.message));
        if (newer.isNotEmpty) _arm();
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
      final response = await dio.get<Object>('/api/basket/full');
      return readBasket(response.data);
    } on DioException catch (error) {
      throw _error(error);
    }
  }

  Future<void> _run(Future<BasketView> Function(Dio dio) action) async {
    final dio = ref.read(dioProvider);
    try {
      final next = adoptSelection(await action(dio), state.value);
      _base = _pending.isEmpty ? null : next;
      state = AsyncData(_pending.isEmpty ? next : applyEdits(next, _pending));
      if (_pending.isNotEmpty) _arm();
    } on DioException catch (error) {
      final current = state.value;
      final failure = _error(error);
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

ApiException _error(DioException error) {
  final parsed = error.error;
  if (parsed is ApiException) return parsed;
  return ApiException(AppText.requestFailed);
}
