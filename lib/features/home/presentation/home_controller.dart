import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../../core/api/generated/idol_api.dart';
import '../../../web_pages.dart';

final homeLoaderProvider = Provider<Future<MainPageSlide> Function()>((ref) {
  final api = ref.watch(idolApiProvider);
  return () async {
    try {
      return await api.pages.getMainPageData();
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
  Future<MainPageSlide> build() => ref.watch(homeLoaderProvider)();
}
