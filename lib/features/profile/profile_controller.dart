import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/api/generated/loyalty/models/customer_info_response.dart';
import '../../web_pages.dart';

class Cabinet {
  const Cabinet({required this.name, this.loyalty});

  final String name;
  final CustomerInfoResponse? loyalty;
}

final cabinetProvider = AsyncNotifierProvider<CabinetController, Cabinet?>(
  CabinetController.new,
);

class CabinetController extends AsyncNotifier<Cabinet?> {
  @override
  Future<Cabinet?> build() async {
    await ref.watch(sessionUserProvider.future);
    final session = ref.read(apiSessionProvider);
    final jwt = await session.readJwt();
    if (jwt == null || jwt.isEmpty) return null;
    final user = await session.readUser();
    final name = [user?.name, user?.lastName]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
    CustomerInfoResponse? loyalty;
    try {
      loyalty = await ref.read(idolApiProvider).loyalty.getIdolLoyaltyInfo();
    } on DioException catch (error) {
      final parsed = error.error;
      if (parsed is ApiException && parsed.statusCode == 401) return null;
    }
    return Cabinet(
      name: name.isEmpty ? AppText.cabinet : name,
      loyalty: loyalty,
    );
  }

  Future<void> logout() async {
    await endSession(ref.read(dioProvider), ref.read(apiSessionProvider));
    state = const AsyncData(null);
  }
}
