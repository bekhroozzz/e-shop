import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_config.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../web_pages.dart';
import '../cart/basket_controller.dart';
import '../product/product_info.dart';
import 'checkout.dart';
import 'checkout_controller.dart';
import 'courier.dart';
import 'courier_form.dart';
import 'pickup_map_screen.dart';
import 'pickup_points.dart';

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
  final orders = await ref.read(checkoutProvider.notifier).place(body);
  if (orders.isEmpty) return;
  // The order exists now. Nothing below may skip the reload or the final page.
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
        _Header(onBack: () => context.pop()),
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
    this.onPlace,
    this.onRefresh,
    this.loadAddresses,
    this.loadIntervals,
    this.suggest,
  });

  final CheckoutState state;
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
          _Header(onBack: widget.onBack),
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

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: SizedBox(
          height: AppSpacing.navBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: onBack,
                    behavior: HitTestBehavior.opaque,
                    child: SvgPicture.asset(
                      'assets/icons/product_back.svg',
                      width: AppSpacing.s24,
                      height: AppSpacing.s24,
                    ),
                  ),
                ),
                Text(
                  AppText.checkoutTitle.toUpperCase(),
                  style: AppTextStyles.textM.copyWith(
                    fontVariations: const [FontVariation.weight(500)],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryBlock extends StatelessWidget {
  const _DeliveryBlock({
    required this.state,
    required this.delivery,
    required this.onCity,
    required this.onDelivery,
    required this.onPoint,
    required this.onTip,
    required this.pointKey,
    required this.courierKey,
    this.loadAddresses,
    this.loadIntervals,
    this.suggest,
  });

  final CheckoutState state;
  final CheckoutDelivery? delivery;
  final VoidCallback onCity;
  final ValueChanged<String> onDelivery;
  final ValueChanged<String> onPoint;
  final void Function(BuildContext anchor, String key, String size) onTip;
  final GlobalKey Function(String code) pointKey;
  final GlobalKey<CourierFormState> courierKey;
  final Future<List<CourierAddress>> Function()? loadAddresses;
  final Future<CourierIntervals> Function(Map<String, Object?> body)?
  loadIntervals;
  final Future<List<AddressHit>> Function(String query)? suggest;

  @override
  Widget build(BuildContext context) {
    final data = state.data;
    final shipments = delivery == null
        ? const <CheckoutShipment>[]
        : activeShipments(delivery!);
    final split = delivery != null && splitDelivery(delivery!);
    final courier = isCourier(delivery?.code);
    final noDelivery = data.deliveries.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!noDelivery) ...[
          _Cards(
            children: [
              for (final item in data.deliveries)
                _RadioCard(
                  key: Key('delivery-${item.code}'),
                  title: item.name,
                  caption: deliveryCaption(item),
                  selected: delivery?.code == item.code,
                  onTap: () => onDelivery(item.code),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
        _Line(
          icon: 'assets/icons/profile_pin.svg',
          text: data.cityName,
          onTap: onCity,
        ),
        if (noDelivery) ...[
          const SizedBox(height: AppSpacing.s12),
          const _Callout(
            text: Text(AppText.noDelivery, style: AppTextStyles.textS),
          ),
        ],
        if (delivery?.payAttention != null &&
            delivery!.payAttention != AppText.recipientNote &&
            !split) ...[
          const SizedBox(height: AppSpacing.s12),
          _Callout(
            text: Text(delivery!.payAttention!, style: AppTextStyles.textS),
          ),
        ],
        if (split && !courier) ...[
          const SizedBox(height: AppSpacing.s12),
          _Callout(
            text: Text.rich(
              TextSpan(
                style: AppTextStyles.textS,
                children: [
                  TextSpan(
                    text: parcelsLead(shipments.length),
                    style: _mediumS,
                  ),
                  const TextSpan(text: AppText.parcelsRest),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        if (courier)
          CourierForm(
            key: courierKey,
            delivery: delivery!,
            items: data.items,
            unavailable: data.unavailable,
            cityName: data.cityName,
            onTip: onTip,
            keyFor: pointKey,
            loadAddresses: loadAddresses,
            loadIntervals: loadIntervals,
            suggest: suggest,
          )
        else if (shipments.isEmpty)
          _Goods(
            title: AppText.yourItems,
            items: data.items,
            shipment: 'order',
            onTip: onTip,
          )
        else
          for (var i = 0; i < shipments.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s24),
            _Goods(
              title: shipmentTitle(delivery!, shipments[i], i),
              items: itemsFor(shipments[i], data.items),
              shipment: shipments[i].code,
              onTip: onTip,
              dimIds: _dimIds(
                delivery!,
                selectedPoint(
                  state.saved,
                  state.draft,
                  shipments[i].code,
                  delivery!.code,
                  shareStore: isStoreDelivery(delivery!.code) && !split,
                ),
              ),
            ),
            if (asksForPoint(delivery!.code)) ...[
              const SizedBox(height: AppSpacing.s12),
              _PointSlot(
                key: pointKey(shipments[i].code),
                store: isStoreDelivery(delivery!.code),
                loading: state.refreshing,
                point: selectedPoint(
                  state.saved,
                  state.draft,
                  shipments[i].code,
                  delivery!.code,
                  shareStore: isStoreDelivery(delivery!.code) && !split,
                ),
                showError:
                    state.showPickupError &&
                    selectedPoint(
                          state.saved,
                          state.draft,
                          shipments[i].code,
                          delivery!.code,
                          shareStore: isStoreDelivery(delivery!.code) && !split,
                        ) ==
                        null,
                onTap: () => onPoint(shipments[i].code),
              ),
            ],
          ],
        if (asksForPoint(delivery?.code) && shipments.isEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          _PointSlot(
            key: pointKey(delivery!.code),
            store: isStoreDelivery(delivery!.code),
            loading: state.refreshing,
            point: null,
            showError: state.showPickupError && state.draft.points.isEmpty,
            onTap: () => onPoint(delivery!.code),
          ),
        ],
        if (!courier && !split && data.unavailable.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s24),
          _Goods(
            title: AppText.unavailableItems,
            note: AppText.unavailableNote,
            items: data.unavailable,
            shipment: 'unavailable',
            faded: true,
            onTip: onTip,
          ),
        ],
      ],
    );
  }
}

class _Goods extends StatelessWidget {
  const _Goods({
    required this.title,
    required this.items,
    required this.shipment,
    required this.onTip,
    this.note,
    this.faded = false,
    this.dimIds,
  });

  final String title;
  final String? note;
  final List<CheckoutItem> items;
  final String shipment;
  final bool faded;

  /// Ids the chosen store can hand over. Anything else is drawn at 10%.
  final Set<String>? dimIds;
  final void Function(BuildContext anchor, String key, String size) onTip;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: AppTextStyles.textMSemibold),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            note!,
            style: AppTextStyles.textS.copyWith(color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            for (final item in items)
              _Thumb(
                key: Key('item-$shipment-${item.productId}'),
                item: item,
                faded: faded,
                dimmed:
                    dimIds != null && !dimIds!.contains('${item.productId}'),
                onTip: item.size.isEmpty
                    ? null
                    : (anchor) => onTip(
                        anchor,
                        '$shipment-${item.productId}',
                        item.size,
                      ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    super.key,
    required this.item,
    required this.faded,
    required this.dimmed,
    required this.onTip,
  });

  final CheckoutItem item;
  final bool faded;
  final bool dimmed;
  final void Function(BuildContext anchor)? onTip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTip == null ? null : () => onTip!(context),
      child: SizedBox(
        width: AppSpacing.checkoutThumbW,
        height: AppSpacing.checkoutThumbH,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: dimmed ? 0.1 : 1,
              child: _Photo(url: item.picture),
            ),
            if (faded) const ColoredBox(color: AppColors.imageWash),
            if (item.quantity > 1)
              Positioned(
                right: 0,
                bottom: 0,
                child: ColoredBox(
                  color: AppColors.backgroundSecondary,
                  child: SizedBox(
                    width: AppSpacing.s16,
                    child: Text(
                      '${item.quantity}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.textS.copyWith(
                        fontVariations: const [FontVariation.weight(600)],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const ColoredBox(color: AppColors.backgroundSecondary);
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          const ColoredBox(color: AppColors.backgroundSecondary),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.size);

  final String size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ColoredBox(
          color: AppColors.controlPrimary,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s8),
            child: Text(
              size,
              style: AppTextStyles.textS.copyWith(
                color: AppColors.textInversion,
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(left: AppSpacing.s16),
          child: CustomPaint(size: Size(8, 4), painter: _Tail()),
        ),
      ],
    );
  }
}

class _Tail extends CustomPainter {
  const _Tail();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.controlPrimary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PointSlot extends StatelessWidget {
  const _PointSlot({
    super.key,
    required this.point,
    required this.showError,
    required this.onTap,
    required this.store,
    this.loading = false,
  });

  final SavedPoint? point;
  final bool showError;
  final VoidCallback onTap;
  final bool store;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final chosen = point;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chosen != null) ...[
          Text(chosen.title.toUpperCase(), style: _mediumS),
          if (chosen.metro != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Row(
              children: [
                Container(
                  width: AppSpacing.s8,
                  height: AppSpacing.s8,
                  decoration: BoxDecoration(
                    color: _metroPaint(chosen.metroColor),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Text(chosen.metro!, style: AppTextStyles.textM),
                ),
              ],
            ),
          ],
          if (chosen.address.isNotEmpty)
            Text(chosen.address, style: AppTextStyles.textM),
          if (chosen.hours != null)
            Text(
              chosen.hours!,
              style: AppTextStyles.textM.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          if (chosen.deliveryLine != null)
            Text(chosen.deliveryLine!, style: _pointDetail),
          if (chosen.note != null)
            Text(chosen.note!, style: AppTextStyles.textM),
          if (chosen.rules != null)
            Text(
              '${AppText.deliveryTerms}${chosen.rules}',
              style: _pointDetail,
            ),
          if (chosen.payments != null)
            Text(
              '${AppText.payMethods}${chosen.payments}',
              style: _pointDetail,
            ),
          if (chosen.attention != null) ...[
            const SizedBox(height: AppSpacing.s8),
            _Callout(text: Text(chosen.attention!, style: AppTextStyles.textS)),
          ] else if (!store) ...[
            const SizedBox(height: AppSpacing.s8),
            _Callout(
              text: Text.rich(
                TextSpan(
                  style: AppTextStyles.textS,
                  children: [
                    const TextSpan(text: AppText.passportLead),
                    TextSpan(text: AppText.passportWord, style: _mediumS),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s8),
        ],
        AppButton(
          label: pointButtonLabel(
            store ? 'omni' : 'pickup',
            chosen: chosen != null,
          ),
          view: chosen == null
              ? AppButtonView.primary
              : AppButtonView.secondary,
          small: true,
          expand: true,
          loading: loading,
          onPressed: onTap,
        ),
        if (showError) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            store ? AppText.storeRequired : AppText.pickupRequired,
            style: AppTextStyles.textM.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({required this.text});

  final Widget text;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20,
          vertical: AppSpacing.s16,
        ),
        child: Row(
          children: [
            const _InfoMark(),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: text),
          ],
        ),
      ),
    );
  }
}

class _InfoMark extends StatelessWidget {
  const _InfoMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.s24,
      height: AppSpacing.s24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.textPrimary),
      ),
      child: const Text('i', style: AppTextStyles.textM),
    );
  }
}

class _Recipient extends StatelessWidget {
  const _Recipient({
    required this.name,
    required this.phone,
    required this.email,
    required this.mailing,
    required this.checked,
    required this.onMailing,
  });

  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final bool mailing;
  final bool checked;
  final ValueChanged<bool> onMailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppText.recipient.toUpperCase(),
          style: AppTextStyles.textMSemibold,
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          AppText.recipientNote,
          style: AppTextStyles.textS.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s12),
        _Field(icon: 'assets/icons/profile_user.svg', controller: name),
        const SizedBox(height: AppSpacing.s12),
        _Field(
          icon: 'assets/icons/profile_phone.svg',
          controller: phone,
          type: TextInputType.phone,
        ),
        const SizedBox(height: AppSpacing.s12),
        _Field(
          icon: 'assets/icons/profile_mail.svg',
          controller: email,
          type: TextInputType.emailAddress,
        ),
        if (mailing) ...[
          const SizedBox(height: AppSpacing.s12),
          _Mailing(checked: checked, onChanged: onMailing),
        ],
      ],
    );
  }
}

class _Mailing extends StatefulWidget {
  const _Mailing({required this.checked, required this.onChanged});

  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  State<_Mailing> createState() => _MailingState();
}

class _MailingState extends State<_Mailing> {
  late final _link = TapGestureRecognizer()
    ..onTap = () => _open(context, AppText.privacy, '/privacy-policy/');

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.textS.copyWith(color: AppColors.textSecondary);
    return GestureDetector(
      onTap: () => widget.onChanged(!widget.checked),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s2),
            child: Container(
              width: AppSpacing.s12,
              height: AppSpacing.s12,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.controlSecondary),
              ),
              child: widget.checked
                  ? SvgPicture.asset(
                      'assets/icons/check.svg',
                      width: AppSpacing.s12,
                      height: AppSpacing.s12,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: style,
                children: [
                  const TextSpan(text: AppText.mailingLead),
                  TextSpan(
                    text: AppText.personalDataLink,
                    style: style.copyWith(decoration: TextDecoration.underline),
                    recognizer: _link,
                  ),
                  const TextSpan(text: AppText.mailingRest),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Payments extends StatelessWidget {
  const _Payments({
    required this.payments,
    required this.chosen,
    required this.cashBlocked,
    required this.saveCard,
    required this.onPayment,
    required this.onSaveCard,
  });

  final List<CheckoutPayment> payments;
  final CheckoutPayment? chosen;
  final bool cashBlocked;
  final bool saveCard;
  final ValueChanged<CheckoutPayment> onPayment;
  final ValueChanged<bool> onSaveCard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppText.paymentMethods.toUpperCase(),
          style: AppTextStyles.textMSemibold,
        ),
        const SizedBox(height: AppSpacing.s12),
        _Cards(
          children: [
            for (final payment in payments)
              _RadioCard(
                key: Key('payment-${payment.key}'),
                title: payment.name,
                caption: paymentCaption(payment, cashBlocked: cashBlocked),
                badge: payment.shortLabel,
                selected: chosen?.key == payment.key,
                enabled: paymentEnabled(payment, cashBlocked: cashBlocked),
                onTap: () {
                  if (!paymentEnabled(payment, cashBlocked: cashBlocked)) {
                    return;
                  }
                  onPayment(payment);
                },
              ),
          ],
        ),
        if (showsSaveCard(chosen)) ...[
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: Text(AppText.saveCard, style: AppTextStyles.textS),
              ),
              _Switch(
                key: const Key('save-card'),
                on: saveCard,
                onTap: () => onSaveCard(!saveCard),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({super.key, required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 30,
        height: AppSpacing.s16,
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: on ? AppColors.controlPrimary : AppColors.textSecondary,
          borderRadius: BorderRadius.circular(AppRadius.tabBar),
        ),
        child: Container(
          width: AppSpacing.s16,
          height: AppSpacing.s12,
          decoration: BoxDecoration(
            color: AppColors.backgroundBase,
            borderRadius: BorderRadius.circular(AppRadius.tabBar),
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.data,
    required this.draft,
    required this.refreshing,
    required this.promo,
    required this.promoOpen,
    required this.onPromoOpen,
    required this.onPromo,
    required this.onPay,
  });

  final CheckoutData data;
  final CheckoutDraft draft;
  final bool refreshing;
  final TextEditingController promo;
  final bool promoOpen;
  final VoidCallback onPromoOpen;
  final VoidCallback onPromo;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final count = data.totalProducts > 0
        ? data.totalProducts
        : data.items.fold<int>(0, (sum, item) => sum + item.quantity);
    final bonus = bonusLine(data.loyaltyToAdd);
    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s24,
          AppSpacing.s20,
          AppSpacing.s24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppText.yourOrder.toUpperCase(),
              style: AppTextStyles.textMSemibold,
            ),
            const SizedBox(height: AppSpacing.s16),
            _Money(
              '${AppText.goods}: $count ${AppText.pieces}',
              formatRubles(data.totalBasePrice),
            ),
            if (data.totalDiscount > 0) ...[
              const SizedBox(height: AppSpacing.s4),
              _Money(AppText.discount, '– ${formatRubles(data.totalDiscount)}'),
            ],
            const SizedBox(height: AppSpacing.s4),
            _Money(AppText.deliveryCost, formatRubles(data.deliveryPrice)),
            const SizedBox(height: AppSpacing.s8),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.controlBorder,
            ),
            if (promoOpen)
              TextField(
                controller: promo,
                style: AppTextStyles.textS,
                cursorColor: AppColors.textPrimary,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onPromo(),
                decoration: InputDecoration(
                  hintText: AppText.enterPromo,
                  hintStyle: AppTextStyles.textS.copyWith(
                    color: AppColors.textPrimaryDisabled,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s8,
                  ),
                  border: InputBorder.none,
                ),
              )
            else
              TextButton(
                onPressed: onPromoOpen,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  AppText.enterPromo.toUpperCase(),
                  style: AppTextStyles.buttonM,
                ),
              ),
            if (data.promoError != null)
              Text(
                data.promoError!,
                style: AppTextStyles.textS.copyWith(color: AppColors.error),
              ),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.controlBorder,
            ),
            const SizedBox(height: AppSpacing.s8),
            _Money(
              AppText.total.toUpperCase(),
              formatRubles(data.totalPrice),
              strong: true,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppButton(
              key: const Key('pay'),
              label: payLabel(data, draft),
              small: true,
              expand: true,
              loading: refreshing,
              onPressed: onPay,
            ),
            if (bonus.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s16),
              Text(
                bonus,
                style: AppTextStyles.textS,
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            const _Consent(),
          ],
        ),
      ),
    );
  }
}

class _Money extends StatelessWidget {
  const _Money(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? AppTextStyles.textMSemibold : AppTextStyles.textM;
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}

class _Consent extends StatefulWidget {
  const _Consent();

  @override
  State<_Consent> createState() => _ConsentState();
}

class _ConsentState extends State<_Consent> {
  late final _offer = TapGestureRecognizer()
    ..onTap = () => _open(context, AppText.offer, '/offer/');
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => _open(context, AppText.privacy, '/privacy-policy/');

  @override
  void dispose() {
    _offer.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.textS.copyWith(color: AppColors.textSecondary);
    final link = style.copyWith(decoration: TextDecoration.underline);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: AppText.consentLead),
          TextSpan(text: AppText.offerTerms, style: link, recognizer: _offer),
          const TextSpan(text: AppText.consentMid),
          TextSpan(
            text: AppText.privacyTerms,
            style: link,
            recognizer: _privacy,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.s4),
              SizedBox(width: AppSpacing.checkoutCard, child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _RadioCard extends StatelessWidget {
  const _RadioCard({
    super.key,
    required this.title,
    required this.caption,
    required this.onTap,
    this.badge,
    this.selected = false,
    this.enabled = true,
  });

  final String title;
  final String caption;
  final String? badge;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor = enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary;
    final captionColor = selected && enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.backgroundBase
              : AppColors.backgroundDisabled,
          border: Border.all(
            color: selected && enabled
                ? AppColors.controlPrimary
                : AppColors.controlBorder,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.s4,
                runSpacing: AppSpacing.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: AppTextStyles.textS.copyWith(
                      color: titleColor,
                      fontVariations: const [FontVariation.weight(500)],
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                        vertical: AppSpacing.s2,
                      ),
                      decoration: BoxDecoration(
                        color: selected && enabled
                            ? AppColors.controlPrimary
                            : AppColors.controlPrimaryDisabled,
                        borderRadius: BorderRadius.circular(AppRadius.tabBar),
                      ),
                      child: Text(
                        badge!.toUpperCase(),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textInversion,
                          fontVariations: const [FontVariation.weight(500)],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                caption,
                style: AppTextStyles.textS.copyWith(color: captionColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, required this.onTap});

  final String icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.controlSecondary)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                icon,
                width: AppSpacing.s16,
                height: AppSpacing.s16,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(child: Text(text, style: AppTextStyles.textS)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.icon, required this.controller, this.type});

  final String icon;
  final TextEditingController controller;
  final TextInputType? type;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.controlSecondary)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
        child: Row(
          children: [
            SvgPicture.asset(
              icon,
              width: AppSpacing.s16,
              height: AppSpacing.s16,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: type,
                style: AppTextStyles.textS,
                cursorColor: AppColors.textPrimary,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: AppSpacing.s12,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Set<String>? _dimIds(CheckoutDelivery delivery, SavedPoint? point) {
  if (delivery.code != 'omni') return null;
  final ids = point?.availableIds ?? const <String>[];
  if (ids.isEmpty) return null;
  return ids.toSet();
}

Color _metroPaint(String? raw) {
  if (raw == null) return AppColors.textSecondary;
  var hex = raw.replaceFirst('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  final value = int.tryParse(hex, radix: 16);
  if (value == null) return AppColors.textSecondary;
  return Color(value);
}

void _open(BuildContext context, String title, String path) {
  context.push(
    Uri(
      path: '/webview',
      queryParameters: {'title': title, 'path': path},
    ).toString(),
  );
}

final _mediumS = AppTextStyles.textS.copyWith(
  fontVariations: const [FontVariation.weight(500)],
);

final _pointDetail = AppTextStyles.textM.copyWith(
  color: AppColors.textSecondary,
);
