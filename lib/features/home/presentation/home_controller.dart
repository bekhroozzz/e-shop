import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../../core/api/generated/idol_api.dart';
import '../../../web_pages.dart';

final homeLoaderProvider = Provider<Future<MainPageSlide> Function(int page)>((
  ref,
) {
  final dio = ref.watch(dioProvider);
  return (page) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/api/main/page',
        queryParameters: {'page': page},
      );
      final data = response.data ?? <String, dynamic>{};
      // shortcut: live look blocks send animationType: null, and the
      // generated check rejects that. Drop the key so fromJson can run.
      _dropNull(data, 'animationType');
      return MainPageSlide.fromJson(data);
    } on DioException catch (error) {
      final parsed = error.error;
      if (parsed is ApiException) throw parsed;
      throw ApiException(AppText.requestFailed);
    }
  };
});

final homeProvider = AsyncNotifierProvider<HomeController, MainPageSlide>(
  HomeController.new,
);

class HomeController extends AsyncNotifier<MainPageSlide> {
  @override
  Future<MainPageSlide> build() => ref.watch(homeLoaderProvider)(1);
}

/// Coverflow placement. [t] is 0 at the start of the move and 1 at rest.
/// [direction] is 1 for next and -1 for previous.
/// [entering] is the slide that becomes current.
class HomeSlideShift {
  const HomeSlideShift(this.x, this.scale, this.parallax);

  /// Fraction of the slide width. Positive moves right.
  final double x;

  final double scale;

  /// Fraction of the slide width applied to the hero picture.
  final double parallax;
}

const homeSlideMs = 1000;
const homePeekScale = 0.86;
const homeParallax = 0.08;

HomeSlideShift homeSlideShift({
  required double t,
  required int direction,
  required bool entering,
}) {
  final peek = homePeekScale;
  if (entering) {
    return HomeSlideShift(
      (1 - t) * direction,
      peek + (1 - peek) * t,
      (1 - t) * -direction * homeParallax,
    );
  }
  return HomeSlideShift(
    -t * direction,
    1 - (1 - peek) * t,
    t * direction * homeParallax,
  );
}

void _dropNull(Object? node, String key) {
  if (node is Map) {
    node.removeWhere((name, value) => name == key && value == null);
    for (final value in node.values) {
      _dropNull(value, key);
    }
  } else if (node is List) {
    for (final value in node) {
      _dropNull(value, key);
    }
  }
}
