import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_config.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_back_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_notice.dart';
import '../../core/widgets/app_refresh.dart';
import '../../core/widgets/app_switch.dart';
import '../../core/widgets/item_thumb.dart';
import '../../web_pages.dart';
import '../cart/basket_controller.dart';
import '../city/city_picker.dart';
import 'checkout.dart';
import 'checkout_controller.dart';
import 'courier.dart';
import 'courier_form.dart';
import 'pickup_map_screen.dart';
import 'pickup_points.dart';

part 'checkout_sections.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  var _shown = false;
  late final CheckoutStore _store;

  @override
  void dispose() {
    // The next checkout starts clean. ref is already unsafe here.
    _store.write(const []);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _store = ref.read(checkoutStoreProvider);
    // The route must paint a loader first. Watching a ready checkout
    // builds the whole page inside the transition and the cart never leaves.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(checkoutProvider);
      setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) {
      return _shell(context, const Center(child: AppLoader()));
    }
    final quote = ref.watch(checkoutProvider);
    return quote.when(
      skipLoadingOnRefresh: false,
      loading: () => _shell(context, const Center(child: AppLoader())),
      error: (error, _) => _shell(
        context,
        AppErrorState(
          message: error is ApiException
              ? error.message
              : AppText.requestFailed,
          onRetry: () => ref.invalidate(checkoutProvider),
        ),
      ),
      data: (state) => CheckoutPage(
        state: state,
        region: ref.watch(cityProvider.select((city) => city.region)),
        onBack: () => context.pop(),
        onCity: () => showCities(context),
        onDelivery: (code) {
          ref.read(checkoutProvider.notifier).selectDelivery(code);
        },
        onPayment: (payment) {
          ref.read(checkoutProvider.notifier).selectPayment(payment);
        },
        onSaveCard: (value) {
          ref.read(checkoutProvider.notifier).toggleSaveCard(value);
        },
        onPromo: (code) {
          ref.read(checkoutProvider.notifier).applyPromo(code);
        },
        onPoint: (shipment) => _pickPoint(context, ref, state, shipment),
        onMissing: () => ref.read(checkoutProvider.notifier).markMissing(),
        onPlace: (body) => _place(context, ref, body),
        loadAddresses: () =>
            ref.read(checkoutProvider.notifier).loadAddresses(),
        loadIntervals: (body) =>
            ref.read(checkoutProvider.notifier).loadIntervals(body),
        suggest: (query) => ref
            .read(checkoutProvider.notifier)
            .suggestAddress(
              query: query,
              cityKladrId: state.data.cityKladr ?? '',
              region: dadataRegion(state.data.cityName),
            ),
        onRefresh: () => refreshPage(
          ref,
          () => ref.read(checkoutProvider.notifier).reload(),
        ),
      ),
    );
  }
}

Future<void> _place(
  BuildContext context,
  WidgetRef ref,
  Map<String, Object?> body,
) async {
  // ref is unsafe once the screen is gone, and the order may land after that.
  final basket = ref.read(smallBasketProvider.notifier);
  final promo = ref.read(promoCodeProvider.notifier);
  final orders = await ref.read(checkoutProvider.notifier).place(body);
  if (orders.isEmpty) return;
  // The order exists now. Nothing below may skip the reload or the final page.
  promo.set('');
  unawaited(basket.reload());
  if (!context.mounted) return;
  final payment = body['payment'];
  final code = payment is Map ? payment['code'] : null;
  PlacedOrder? unpaid;
  for (final order in orders) {
    if (!order.payed && order.url.isNotEmpty) {
      unpaid = order;
      break;
    }
  }
  if (unpaid != null && code != 'cash') {
    try {
      await openPaymentLink(context, unpaid.url);
    } catch (_) {
      // The final page offers payment again.
    }
  }
  if (!context.mounted) return;
  context.go('/cart/final/${orders.first.id}');
}

Widget _shell(BuildContext context, Widget body) {
  return Material(
    color: AppColors.backgroundBase,
    child: Column(
      children: [
        AppBackBar(title: AppText.checkoutTitle, onBack: () => context.pop()),
        Expanded(child: body),
      ],
    ),
  );
}

Future<void> _pickPoint(
  BuildContext context,
  WidgetRef ref,
  CheckoutState state,
  String shipment,
) async {
  final delivery = chosenDelivery(state.data, state.draft);
  if (delivery == null) return;
  final store = isStoreDelivery(delivery.code);
  final place = await Navigator.of(context).push<PickupPlace>(
    MaterialPageRoute(
      builder: (context) => PickupMapPage(
        store: store,
        showMap: AppConfig.yandexMapApiKey.isNotEmpty,
        load: () => ref
            .read(checkoutProvider.notifier)
            .loadPoints(
              delivery.id,
              shipment,
              items: state.data.items,
              store: store,
            ),
      ),
    ),
  );
  if (place == null || !context.mounted) return;
  await ref
      .read(checkoutProvider.notifier)
      .choosePoint(
        SavedPoint(
          id: place.id,
          shipmentCode: place.shipmentCode.isEmpty
              ? shipment
              : place.shipmentCode,
          deliveryCode: delivery.code,
          title: place.slotTitle(store: store),
          address: place.address,
          metro: place.metro,
          metroColor: place.metroColor,
          hours: place.hours,
          note: place.availability.isEmpty ? null : place.availability,
          availableIds: [
            for (final product in place.products)
              if (product.available) product.id,
          ],
          dispatchWarehouse: place.warehouse,
        ),
        pickupType: place.fitting ? 'fitting' : null,
      );
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.state,
    required this.onBack,
    required this.onCity,
    required this.onDelivery,
    required this.onPayment,
    required this.onSaveCard,
    required this.onPromo,
    required this.onPoint,
    required this.onMissing,
    this.region = '',
    this.onPlace,
    this.onRefresh,
    this.loadAddresses,
    this.loadIntervals,
    this.suggest,
  });

  final CheckoutState state;
  final String region;
  final VoidCallback onBack;
  final VoidCallback onCity;
  final ValueChanged<String> onDelivery;
  final ValueChanged<CheckoutPayment> onPayment;
  final ValueChanged<bool> onSaveCard;
  final ValueChanged<String> onPromo;
  final ValueChanged<String> onPoint;
  final String? Function() onMissing;
  final Future<void> Function(Map<String, Object?> body)? onPlace;
  final Future<void> Function()? onRefresh;
  final Future<List<CourierAddress>> Function()? loadAddresses;
  final Future<CourierIntervals> Function(Map<String, Object?> body)?
  loadIntervals;
  final Future<List<AddressHit>> Function(String query)? suggest;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _scroll = ScrollController();
  final _gate = PayLock();
  final _keys = <String, GlobalKey>{};
  final _courier = GlobalKey<CourierFormState>();
  late final _name = TextEditingController(text: widget.state.data.user.name);
  late final _phone = TextEditingController(text: widget.state.data.user.phone);
  late final _email = TextEditingController(text: widget.state.data.user.email);
  late final _promo = TextEditingController(text: widget.state.draft.promoCode);
  var _promoOpen = false;
  var _mailing = true;
  var _placing = false;
  var _placed = false;
  String? _orderError;
  String? _tip;
  OverlayEntry? _tipEntry;

  @override
  void didUpdateWidget(CheckoutPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final was = oldWidget.state.data.user;
    final user = widget.state.data.user;
    _follow(_name, was.name, user.name);
    _follow(_phone, was.phone, user.phone);
    _follow(_email, was.email, user.email);
  }

  /// A changed profile replaces only a field the user has not edited.
  void _follow(TextEditingController field, String was, String now) {
    if (was != now && field.text == was) field.text = now;
  }

  @override
  void dispose() {
    _hideTip();
    _scroll.dispose();
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _promo.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String code) => _keys.putIfAbsent(code, GlobalKey.new);

  Future<void> _pay() async {
    if (widget.state.refreshing || _placing || _placed) return;
    if (!_gate.take()) return;
    try {
      final courier = await _courier.currentState?.markMissing();
      final code = courier ?? widget.onMissing();
      if (code != null) {
        final done = Completer<void>();
        WidgetsBinding.instance.addPostFrameCallback((_) => done.complete());
        await done.future;
        if (!mounted) return;
        final target = _keyFor(code).currentContext;
        if (target == null || !target.mounted) return;
        await Scrollable.ensureVisible(
          target,
          alignment: 0.3,
          duration: const Duration(milliseconds: 250),
        );
        return;
      }
      if (_name.text.trim().isEmpty ||
          _email.text.trim().isEmpty ||
          _phone.text.trim().isEmpty) {
        setState(() => _orderError = AppText.recipientMissing);
        return;
      }
      final place = widget.onPlace;
      final body = orderBody(
        data: widget.state.data,
        draft: widget.state.draft,
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        mailing: _mailing,
        courier: _courier.currentState?.place(),
      );
      if (place == null || body == null) return;
      setState(() {
        _placing = true;
        _orderError = null;
      });
      await place(body);
      // The order exists. The button stays off until the page is left.
      _placed = true;
    } on ApiException catch (error) {
      if (mounted) setState(() => _orderError = error.message);
    } finally {
      _gate.release();
      if (mounted && _placing && !_placed) setState(() => _placing = false);
    }
  }

  void _toggleTip(BuildContext anchor, String key, String size) {
    if (_tip == key) {
      _hideTip();
      setState(() => _tip = null);
      return;
    }
    _hideTip();
    final box = anchor.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final origin = box.localToGlobal(Offset.zero);
    _tipEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: origin.dx,
        top: origin.dy - 36,
        child: IgnorePointer(child: _Tip(size)),
      ),
    );
    Overlay.of(anchor).insert(_tipEntry!);
    setState(() => _tip = key);
  }

  void _hideTip() {
    _tipEntry?.remove();
    _tipEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final data = state.data;
    final delivery = chosenDelivery(data, state.draft);
    final payment = chosenPayment(data, state.draft);
    final cashBlocked = blocksCash(delivery);
    return Material(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          AppBackBar(title: AppText.checkoutTitle, onBack: widget.onBack),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is UserScrollNotification && _tip != null) {
                  _hideTip();
                  setState(() => _tip = null);
                }
                return false;
              },
              child: AppRefresh(
                onRefresh: widget.onRefresh ?? () async {},
                child: SingleChildScrollView(
                  controller: _scroll,
                  physics: appRefreshPhysics,
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (data.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.s20),
                          child: Text(
                            AppText.checkoutEmpty,
                            style: AppTextStyles.textM,
                          ),
                        )
                      else ...[
                        if (_orderError != null || state.notice != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.s20,
                              AppSpacing.s8,
                              AppSpacing.s20,
                              0,
                            ),
                            child: Text(
                              _orderError ?? state.notice!,
                              style: AppTextStyles.textS.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s16,
                            AppSpacing.s8,
                            AppSpacing.s16,
                            0,
                          ),
                          child: _DeliveryBlock(
                            state: state,
                            region: widget.region,
                            delivery: delivery,
                            onCity: widget.onCity,
                            onDelivery: widget.onDelivery,
                            onPoint: widget.onPoint,
                            onTip: _toggleTip,
                            pointKey: _keyFor,
                            courierKey: _courier,
                            loadAddresses: widget.loadAddresses,
                            loadIntervals: widget.loadIntervals,
                            suggest: widget.suggest,
                          ),
                        ),
                        if (data.deliveries.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s40),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s20,
                            ),
                            child: _Recipient(
                              name: _name,
                              phone: _phone,
                              email: _email,
                              mailing: data.user.mailing,
                              checked: _mailing,
                              onMailing: (value) =>
                                  setState(() => _mailing = value),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s40),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s20,
                            ),
                            child: _Payments(
                              payments: data.payments,
                              chosen: payment,
                              cashBlocked: cashBlocked,
                              saveCard: state.draft.saveCard,
                              onPayment: widget.onPayment,
                              onSaveCard: widget.onSaveCard,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s40),
                          _Summary(
                            data: data,
                            draft: state.draft,
                            refreshing: state.refreshing || _placing,
                            promo: _promo,
                            promoOpen: _promoOpen,
                            onPromoOpen: () =>
                                setState(() => _promoOpen = true),
                            onPromo: () => widget.onPromo(_promo.text),
                            onPay: _pay,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
