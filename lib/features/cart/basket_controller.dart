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

class BasketController extends AsyncNotifier<BasketView> {
  @override
  Future<BasketView> build() => _load();

  Future<void> add(int productId) => _run((dio) async {
    await _location(dio);
    final response = await dio.post<Object>(
      '/api/basket/add',
      data: {'productId': productId, 'quantity': 1},
    );
    return readBasket(response.data);
  });

  Future<void> setQuantity(int basketId, int quantity) => _run((dio) async {
    await _location(dio);
    final promo = state.value?.promoCode;
    final response = await dio.post<Object>(
      '/api/basket/change',
      queryParameters: {
        if (promo != null && promo.isNotEmpty) 'promoCode': promo,
      },
      data: {'basketId': basketId, 'quantity': quantity},
    );
    return readBasket(response.data);
  });

  Future<void> remove(int basketId) => _run((dio) async {
    await _location(dio);
    final response = await dio.delete<Object>('/api/basket/$basketId');
    return readBasket(response.data);
  });

  Future<void> favorite(int productId) async {
    final dio = ref.read(dioProvider);
    try {
      await dio.post<Object>(
        '/api/catalog/favorite-products',
        queryParameters: {'ids[]': productId},
      );
    } on DioException catch (error) {
      final current = state.value;
      if (current == null) return;
      state = AsyncData(current.copy(notice: _error(error).message));
    }
  }

  Future<void> applyPromo(String code) => _run((dio) async {
    final line = state.value?.lines.firstOrNull;
    if (line == null) return state.value ?? const BasketView(lines: [], sum: 0);
    await _location(dio);
    final response = await dio.post<Object>(
      '/api/basket/change',
      queryParameters: {'promoCode': code},
      data: {'basketId': line.basketId, 'quantity': line.quantity},
    );
    return readBasket(response.data);
  });

  Future<BasketView> _load() async {
    final dio = ref.read(dioProvider);
    try {
      await _location(dio);
      final response = await dio.get<Object>('/api/basket/full');
      return readBasket(response.data);
    } on DioException catch (error) {
      throw _error(error);
    }
  }

  Future<void> _run(Future<BasketView> Function(Dio dio) action) async {
    final dio = ref.read(dioProvider);
    try {
      state = AsyncData(await action(dio));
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

  Future<void> _location(Dio dio) async {
    final session = ref.read(apiSessionProvider);
    if (session.locationId != null) return;
    final response = await dio.get<Object>(
      '/api/location/detect/',
      options: Options(extra: const {'skipSession': true}),
    );
    final data = response.data;
    if (data is! Map) return;
    final id = data['id'];
    if (id is int) session.locationId = id;
    final fias = data['fias'];
    if (fias is String && fias.isNotEmpty) session.locationFiasId = fias;
  }
}

ApiException _error(DioException error) {
  final parsed = error.error;
  if (parsed is ApiException) return parsed;
  return ApiException(AppText.requestFailed);
}
