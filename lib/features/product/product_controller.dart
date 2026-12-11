import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import 'product_page.dart';

final productLoaderProvider =
    Provider<Future<ProductPage> Function(String code)>((ref) {
      final dio = ref.watch(dioProvider);
      return (code) => loadProduct(dio, code);
    });

final productProvider = AsyncNotifierProvider.autoDispose
    .family<ProductController, ProductPage, String>(
      ProductController.new,
      retry: (count, error) => null,
    );

class ProductController extends AsyncNotifier<ProductPage> {
  ProductController(this.code);

  final String code;
  var _load = 0;

  @override
  Future<ProductPage> build() {
    ref.watch(cityProvider);
    return ref.read(productLoaderProvider)(code);
  }

  /// Pull-to-refresh and a return to the page. A failed load keeps the
  /// open product. An older response cannot replace a newer one.
  Future<void> reload() async {
    final load = ++_load;
    final next = await ref.read(productLoaderProvider)(code);
    if (!ref.mounted || load != _load) return;
    state = AsyncData(next);
  }
}

Future<ProductPage> loadProduct(Dio dio, String code) async {
  final path = Uri.encodeComponent(code);
  try {
    final results = await Future.wait<Object?>([
      dio.get<Object>('/api/catalog/product/$path/').then((r) => r.data),
      _rails(dio, path),
      _fit(dio, path),
      _options(dio, path),
    ]);
    final details = readProduct(results[0]);
    return ProductPage(
      details: _withExtras(
        details,
        results[2] as ProductFit?,
        results[3] as List<ProductDelivery>?,
      ),
      rails: results[1] as List<ProductRail>,
    );
  } on DioException catch (error) {
    throw apiFailure(error);
  }
}

ProductDetails _withExtras(
  ProductDetails details,
  ProductFit? fit,
  List<ProductDelivery>? deliveries,
) {
  final nextFit = fit == null || fit.isEmpty ? details.fit : fit;
  final nextDeliveries = deliveries == null || deliveries.isEmpty
      ? details.deliveries
      : deliveries;
  if (identical(nextFit, details.fit) &&
      identical(nextDeliveries, details.deliveries)) {
    return details;
  }
  return ProductDetails(
    name: details.name,
    article: details.article,
    description: details.description,
    labels: details.labels,
    images: details.images,
    price: details.price,
    oldPrice: details.oldPrice,
    colors: details.colors,
    sizes: details.sizes,
    available: details.available,
    saleSoon: details.saleSoon,
    unavailableText: details.unavailableText,
    consist: details.consist,
    care: details.care,
    deliveries: nextDeliveries,
    shops: details.shops,
    rating: details.rating,
    points: details.points,
    cityName: details.cityName,
    fit: nextFit,
    careSteps: details.careSteps,
    slides: details.slides,
    flatImage: details.flatImage,
    fitting: details.fitting,
  );
}

/// Card sheet. A failure leaves the header and no row.
Future<ProductRail?> loadMayLike(Dio dio, String code) async {
  try {
    final response = await dio.get<Object>(
      '/api/catalog/product/${Uri.encodeComponent(code)}/linked/may_like/',
    );
    return readMayLike(response.data);
  } catch (_) {
    return null;
  }
}

Future<ProductFit?> _fit(Dio dio, String path) async {
  try {
    final response = await dio.get<Object>(
      '/api/catalog/product/$path/sketches-sizes',
    );
    return readFit(response.data);
  } catch (_) {
    return null;
  }
}

Future<List<ProductDelivery>?> _options(Dio dio, String path) async {
  try {
    final response = await dio.get<Object>(
      '/api/catalog/product/$path/delivery/',
    );
    return readDeliveries(response.data);
  } catch (_) {
    return null;
  }
}

Future<List<ProductRail>> _rails(Dio dio, String path) async {
  try {
    final response = await dio.get<Object>(
      '/api/catalog/product/$path/blocks/',
    );
    return readRails(response.data);
  } catch (_) {
    return const [];
  }
}
