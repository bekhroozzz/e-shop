import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../web_pages.dart';
import '../profile/personal_controller.dart';
import 'checkout.dart';

final checkoutStoreProvider = Provider<CheckoutStore>((ref) => CheckoutStore());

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

  @override
  Future<CheckoutState> build() async {
    ref.listen(cityProvider.select((city) => city.id), (previous, next) {
      if (previous == null || previous == next) return;
      final current = state.value;
      if (current == null) return;
      _reload(current.draft);
    });
    final saved = await ref.read(checkoutStoreProvider).read();
    final draft = CheckoutDraft(
      deliveryCode: saved.isEmpty ? null : saved.first.deliveryCode,
      points: {for (final point in saved) point.shipmentCode: point.id},
    );
    final data = await _withProfile(await _fetch(draft, null));
    return CheckoutState(
      data: data,
      draft: adoptDraft(draft, data),
      saved: saved,
    );
  }

  Future<void> selectDelivery(String code) async {
    final current = state.value;
    if (current == null || current.draft.deliveryCode == code) return;
    var draft = current.draft.copy(deliveryCode: code, points: const {});
    if (current.saved.isNotEmpty && code == current.saved.first.deliveryCode) {
      draft = draft.copy(
        points: {
          for (final point in current.saved) point.shipmentCode: point.id,
        },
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

  Future<void> choosePoint(SavedPoint point) async {
    final current = state.value;
    if (current == null) return;
    final saved = [
      for (final item in current.saved)
        if (item.shipmentCode != point.shipmentCode) item,
      point,
    ];
    await ref.read(checkoutStoreProvider).write(saved);
    final draft = current.draft.copy(
      deliveryCode: point.deliveryCode,
      points: {...current.draft.points, point.shipmentCode: point.id},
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
    await _reload(draft);
  }

  /// Returns the shipment that still needs a point, and reveals the error.
  /// `null` means the form can continue. The order itself is not created.
  String? markMissing() {
    final current = state.value;
    if (current == null) return null;
    final code = firstMissing(current.data, current.draft);
    if (code == null) return null;
    state = AsyncData(current.copy(showPickupError: true, keepNotice: false));
    return code;
  }

  Future<List<PickupSpot>> loadPoints(
    int deliveryId,
    String shipmentCode,
  ) async {
    final dio = ref.read(dioProvider);
    try {
      final response = await dio.get<Object>(
        '/api/delivery/pickup-points/$deliveryId',
        queryParameters: {'shipmentDeliveryCode': shipmentCode},
      );
      return readPickupSpots(response.data);
    } on DioException catch (error) {
      throw _failure(error);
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
      state = AsyncData(
        CheckoutState(
          data: data,
          draft: adoptDraft(draft, data),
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
    try {
      final user = await ref.read(idolApiProvider).user.getCurrentUser();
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
          paymentCode: draft.paymentCode,
          cardId: draft.cardId,
        ),
      );
      return readCheckout(response.data);
    } on DioException catch (error) {
      throw _failure(error);
    }
  }
}

CheckoutPayment? _otherThanCash(CheckoutData data) {
  for (final payment in data.payments) {
    if (payment.code == 'cash' || !payment.active) continue;
    return payment;
  }
  return null;
}

ApiException _failure(DioException error) {
  final parsed = error.error;
  if (parsed is ApiException) return parsed;
  return const ApiException(AppText.requestFailed);
}
