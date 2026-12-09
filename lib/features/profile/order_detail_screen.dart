import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' show max;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_back_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../core/widgets/app_text_field.dart';
import '../../web_pages.dart';
import '../cart/basket_controller.dart';
import 'order_detail.dart';
import 'orders.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.id, this.orderId});

  final String id;
  final String? orderId;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  Timer? _clock;
  var _repeating = false;

  String get _key => orderLookupId(widget.id, widget.orderId);

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  /// The clock runs only while a visible pay deadline is still ahead.
  void _sync(OrderDetail detail, DateTime now) {
    if (detail.shipments.any((s) => s.ticking(now))) {
      _clock ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else {
      _clock?.cancel();
      _clock = null;
    }
  }

  Future<void> _guard(Future<void> Function() run) async {
    try {
      await run();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : AppText.requestFailed,
          ),
        ),
      );
    }
  }

  Future<void> _reload() async {
    await ref.read(orderDetailProvider(_key).notifier).reload();
    if (mounted) ref.invalidate(ordersProvider);
  }

  Future<void> _pay(Shipment s) => _guard(() async {
    final link = s.paymentLink;
    if (link == null) return;
    if (s.paymentCode == 'sber_sbp') {
      final end = s.deadline;
      if (s.payed || (end != null && !end.isAfter(DateTime.now()))) return;
      final payload = await paymentPayload(ref.read(dioProvider), s.id);
      if (!mounted) return;
      await _banks(s, payload);
    } else {
      await openPaymentLink(context, link);
    }
    if (mounted) await _reload();
  });

  Future<void> _banks(Shipment s, String payload) async {
    var banks = const <SbpBank>[];
    try {
      banks = await loadBanks(
        ref.read(dioProvider),
        Platform.isIOS ? 'ios' : 'android',
        payload,
      );
    } on Object {
      // The sheet still opens with the price and no rows.
    }
    if (!mounted) return;
    await _sheet<void>(
      context,
      AppText.chooseBank,
      _BankSheet(
        price: formatRubles(s.totalPrice),
        banks: banks,
        onBank: (bank) => _guard(() async {
          await launchUrl(
            Uri.parse(bank.url),
            mode: LaunchMode.externalApplication,
          );
        }),
      ),
    );
  }

  Future<void> _cancel(Shipment s) async {
    final reason = await _sheet<String>(
      context,
      AppText.cancelTitle,
      const _CancelSheet(),
    );
    if (reason == null || !mounted) return;
    await _guard(() async {
      await cancelOrder(ref.read(dioProvider), s.id, reason);
      await _reload();
    });
  }

  Future<void> _repeat(Shipment s) async {
    setState(() => _repeating = true);
    final dio = ref.read(dioProvider);
    final basket = ref.read(smallBasketProvider.notifier);
    await _guard(() async {
      await repeatOrder(dio, s.id);
      await basket.reload();
      if (!mounted) return;
      ref.invalidate(ordersProvider);
      context.go('/cart');
    });
    if (mounted) setState(() => _repeating = false);
  }

  Future<void> _prolong(Shipment s) => _guard(() async {
    await prolongOrder(ref.read(dioProvider), s.id);
    await _reload();
  });

  Future<void> _map(Shipment s) => _guard(() async {
    final link = s.mapLink;
    if (link == null) return;
    // shortcut: opens the pickup point, not a route from the device, add
    // location when a geolocation package exists.
    await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
  });

  @override
  Widget build(BuildContext context) {
    final order = ref.watch(orderDetailProvider(_key));
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: Column(
        children: [
          AppBackBar(
            title: AppText.backToOrders,
            onBack: () => context.go('/orders'),
          ),
          Expanded(
            child: order.when(
              loading: () => const Center(child: AppLoader()),
              error: (error, _) => AppErrorState(
                message: error is ApiException
                    ? error.message
                    : AppText.requestFailed,
                onRetry: () => ref.invalidate(orderDetailProvider(_key)),
              ),
              data: (detail) {
                final now = DateTime.now();
                _sync(detail, now);
                return OrderDetailView(
                  detail: detail,
                  now: now,
                  repeating: _repeating,
                  onRefresh: ref
                      .read(orderDetailProvider(_key).notifier)
                      .reload,
                  onPay: _pay,
                  onLink: (link) =>
                      _guard(() => openPaymentLink(context, link)),
                  onCancel: _cancel,
                  onRepeat: _repeat,
                  onProlong: _prolong,
                  onProduct: (route) => context.push(route),
                  onMap: _map,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class OrderDetailView extends StatelessWidget {
  const OrderDetailView({
    super.key,
    required this.detail,
    required this.now,
    required this.onRefresh,
    required this.onPay,
    required this.onLink,
    required this.onCancel,
    required this.onRepeat,
    required this.onProlong,
    required this.onProduct,
    required this.onMap,
    this.repeating = false,
  });

  final OrderDetail detail;
  final DateTime now;
  final bool repeating;
  final Future<void> Function() onRefresh;
  final ValueChanged<Shipment> onPay;
  final ValueChanged<String> onLink;
  final ValueChanged<Shipment> onCancel;
  final ValueChanged<Shipment> onRepeat;
  final ValueChanged<Shipment> onProlong;
  final ValueChanged<String> onProduct;
  final ValueChanged<Shipment> onMap;

  @override
  Widget build(BuildContext context) {
    final shipments = detail.shipments;
    return AppRefresh(
      onRefresh: onRefresh,
      child: ListView(
        physics: appRefreshPhysics,
        padding: EdgeInsets.zero,
        children: [
          if (shipments.any((s) => s.paymentError))
            _Declined(many: shipments.length > 1),
          for (var i = 0; i < shipments.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
                child: SizedBox(
                  height: 1,
                  child: ColoredBox(color: AppColors.controlBorder),
                ),
              ),
            _ShipmentBlock(view: this, s: shipments[i]),
          ],
          _Footer(detail: detail),
        ],
      ),
    );
  }
}

const _inset = EdgeInsets.symmetric(horizontal: AppSpacing.s20);

final _secondary = AppTextStyles.textS.copyWith(color: AppColors.textSecondary);

class _Declined extends StatelessWidget {
  const _Declined({required this.many});

  final bool many;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppSpacing.s16),
      padding: const EdgeInsets.all(AppSpacing.s20),
      color: AppColors.backgroundError,
      child: Row(
        children: [
          const Icon(Icons.warning_amber_outlined, size: 24),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: many
                    ? '${AppText.paymentDeclinedLead}${AppText.ofOneOrder} '
                    : AppText.paymentDeclinedLead,
                children: [
                  TextSpan(
                    text: AppText.paymentDeclinedWord,
                    style: AppTextStyles.textMSemibold,
                  ),
                  const TextSpan(text: AppText.paymentDeclinedRest),
                ],
              ),
              style: AppTextStyles.textS,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShipmentBlock extends StatelessWidget {
  const _ShipmentBlock({required this.view, required this.s});

  final OrderDetailView view;
  final Shipment s;

  @override
  Widget build(BuildContext context) {
    final now = view.now;
    final giftCard = view.detail.giftCard;
    final account = s.accountNumber;
    final when = deliveryWhen(s);
    final end = s.deadline;
    final tracking = s.trackingLink;
    final heading = deliveryHeading(s);
    final hasButtons = s.canPay(now) || tracking != null;
    final hasTexts =
        (s.online && account != null) ||
        s.waiting(now) ||
        when != null ||
        _showStoreDays(giftCard);
    final receipts = s.receipts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: _inset.copyWith(top: AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasTexts || hasButtons)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                  child: Row(
                    spacing: AppSpacing.s12,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (s.online && account != null)
                              Text(
                                '${AppText.order} №${dashAccountNumber(account)}'
                                    .toUpperCase(),
                                style: AppTextStyles.textMSemibold,
                              ),
                            if (s.waiting(now))
                              Text.rich(
                                TextSpan(
                                  text: '${AppText.waitingPay.toUpperCase()} ',
                                  children: [
                                    if (end != null)
                                      TextSpan(
                                        text: timeLeft(end, now),
                                        style: const TextStyle(
                                          color: AppColors.error,
                                        ),
                                      ),
                                  ],
                                ),
                                style: AppTextStyles.textS,
                              ),
                            if (when != null)
                              Text(when.toUpperCase(), style: _secondary),
                            if (_showStoreDays(giftCard))
                              Text(
                                '${AppText.storeDays}${s.storeDays}'
                                    .toUpperCase(),
                                style: _secondary,
                              ),
                          ],
                        ),
                      ),
                      if (hasButtons)
                        IntrinsicWidth(
                          child: Column(
                            spacing: AppSpacing.s8,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (s.canPay(now))
                                AppButton(
                                  label:
                                      '${AppText.pay} ${formatRubles(s.totalPrice)}',
                                  small: true,
                                  onPressed: () => view.onPay(s),
                                ),
                              if (tracking != null)
                                AppButton(
                                  label: AppText.track,
                                  view: AppButtonView.secondary,
                                  small: true,
                                  onPressed: () => view.onLink(tracking),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (s.online && s.checkpoints.isNotEmpty)
          _Progress(checkpoints: s.checkpoints, current: s.currentCheckpoint),
        Padding(
          padding: _inset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.s16),
              if (heading.isNotEmpty)
                Text(heading.toUpperCase(), style: AppTextStyles.textM),
              const SizedBox(height: AppSpacing.s4),
              if (s.deliveryTypeName != null)
                Text(s.deliveryTypeName!, style: AppTextStyles.textM),
              if (s.metro != null) _Metro(s: s),
              if (s.description != null)
                Text(s.description!, style: AppTextStyles.textM),
              if (addressLine(s) != null)
                Text(addressLine(s)!, style: AppTextStyles.textM),
              if (s.workTime != null)
                Text(s.workTime!, style: AppTextStyles.textM),
              if (s.conditions != null)
                Text(
                  '${AppText.deliveryTerms}${plain(s.conditions!)}',
                  style: AppTextStyles.textM,
                ),
              if (s.routeDescription != null)
                _Route(s: s, onMap: () => view.onMap(s)),
              const SizedBox(height: AppSpacing.s20),
              if (s.notifications.isNotEmpty)
                _GrayRow(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final text in s.notifications)
                        Text(plain(text), style: AppTextStyles.textM),
                    ],
                  ),
                ),
              if (s.canProlong)
                _GrayRow(
                  child: Row(
                    spacing: AppSpacing.s12,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: '${AppText.attention} ',
                            style: AppTextStyles.textMSemibold,
                            children: const [
                              TextSpan(
                                text: AppText.prolongNote,
                                style: TextStyle(
                                  fontVariations: [FontVariation.weight(400)],
                                ),
                              ),
                            ],
                          ),
                          style: AppTextStyles.textS,
                        ),
                      ),
                      AppButton(
                        label: AppText.prolong,
                        small: true,
                        onPressed: () => view.onProlong(s),
                      ),
                    ],
                  ),
                ),
              for (final item in s.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s24),
                  child: giftCard
                      ? _GiftItem(item: item)
                      : _Item(item: item, onProduct: view.onProduct),
                ),
              Column(
                spacing: AppSpacing.s8,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (s.canCancel)
                    AppButton(
                      label: AppText.cancelOrder,
                      view: AppButtonView.secondary,
                      expand: true,
                      onPressed: () => view.onCancel(s),
                    ),
                  if (receipts.isNotEmpty && receipts.first.link != null)
                    AppButton(
                      label: AppText.purchaseReceipt,
                      view: AppButtonView.secondary,
                      expand: true,
                      onPressed: () => view.onLink(receipts.first.link!),
                    ),
                  for (final receipt in receipts)
                    if (receipt.title == AppText.returnReceipt &&
                        receipt.link != null)
                      AppButton(
                        label: receipt.title!,
                        view: AppButtonView.secondary,
                        expand: true,
                        onPressed: () => view.onLink(receipt.link!),
                      ),
                  if (s.canRepeat)
                    AppButton(
                      label: AppText.repeatOrder,
                      view: AppButtonView.secondary,
                      expand: true,
                      loading: view.repeating,
                      onPressed: () => view.onRepeat(s),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _showStoreDays(bool giftCard) =>
      !giftCard &&
      s.storeDays != null &&
      s.online &&
      !(s.shippingMethod ?? '').contains('delivery');
}

class _GrayRow extends StatelessWidget {
  const _GrayRow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.s20),
      padding: const EdgeInsets.all(AppSpacing.s20),
      color: AppColors.backgroundSecondary,
      child: Row(
        spacing: AppSpacing.s16,
        children: [
          const Icon(Icons.info_outline, size: 24),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _Metro extends StatelessWidget {
  const _Metro({required this.s});

  final Shipment s;

  @override
  Widget build(BuildContext context) {
    final color = parseHexColor(s.metroColor);
    return Row(
      spacing: AppSpacing.s4,
      children: [
        if (color != null)
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: const SizedBox.square(dimension: 8),
          ),
        Flexible(child: Text(s.metro!, style: AppTextStyles.textM)),
      ],
    );
  }
}

class _Route extends StatefulWidget {
  const _Route({required this.s, required this.onMap});

  final Shipment s;
  final VoidCallback onMap;

  @override
  State<_Route> createState() => _RouteState();
}

class _RouteState extends State<_Route> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: GestureDetector(
          onTap: () => setState(() => _open = true),
          child: Text(
            AppText.howToGet.toUpperCase(),
            style: AppTextStyles.textMSemibold.copyWith(
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: '${AppText.howToGet}:\n',
              style: AppTextStyles.textMSemibold,
              children: [
                TextSpan(
                  text: routeHint(widget.s.routeDescription!),
                  style: const TextStyle(
                    fontVariations: [FontVariation.weight(400)],
                  ),
                ),
              ],
            ),
            style: AppTextStyles.textM,
          ),
          if (widget.s.mapLink != null) ...[
            const SizedBox(height: AppSpacing.s8),
            AppButton(
              label: AppText.showOnMap,
              view: AppButtonView.border,
              expand: true,
              onPressed: widget.onMap,
            ),
          ],
        ],
      ),
    );
  }
}

/// Mobile bar from DeliveryStatusProgressBar.vue, scrolled to the end.
class _Progress extends StatefulWidget {
  const _Progress({required this.checkpoints, required this.current});

  final List<Checkpoint> checkpoints;
  final int current;

  @override
  State<_Progress> createState() => _ProgressState();
}

class _ProgressState extends State<_Progress> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.checkpoints;
    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < points.length; i++)
            _Step(
              point: points[i],
              done: i <= widget.current,
              filled: i < widget.current,
              last: i == points.length - 1,
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.point,
    required this.done,
    required this.filled,
    required this.last,
  });

  final Checkpoint point;
  final bool done;
  final bool filled;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final name = point.name?.toUpperCase();
    final date = point.date?.toUpperCase();
    final gap = name == null ? 0.0 : AppSpacing.s12;
    final nameStyle = AppTextStyles.textS.copyWith(
      color: done ? AppColors.textPrimary : AppColors.textSecondaryDisabled,
    );
    final scaler = MediaQuery.textScalerOf(context);
    double width(String? text, TextStyle style) {
      if (text == null) return 0;
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      return painter.width;
    }

    // No Expanded: the bar scrolls sideways, so the label width is measured.
    final label = max(width(date, _secondary), width(name, nameStyle)) + gap;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.textPrimary : AppColors.backgroundBase,
                border: done
                    ? null
                    : Border.all(
                        color: AppColors.controlSecondaryDisabled,
                        width: 2,
                      ),
              ),
              child: const SizedBox.square(dimension: 8),
            ),
            if (!last)
              SizedBox(
                width: max(48, label - 8),
                height: 3,
                child: ColoredBox(
                  color: filled
                      ? AppColors.textPrimary
                      : AppColors.controlSecondaryDisabled,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        Padding(
          padding: EdgeInsets.only(right: gap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (date != null) Text(date, style: _secondary),
              if (name != null) Text(name, style: nameStyle),
            ],
          ),
        ),
      ],
    );
  }
}

class _GiftItem extends StatelessWidget {
  const _GiftItem({required this.item});

  final DetailItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s12,
      children: [
        const SizedBox(
          width: AppSpacing.orderItemW,
          height: AppSpacing.orderGiftH,
          child: ColoredBox(color: AppColors.backgroundSecondary),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppText.giftCard.toUpperCase(), style: AppTextStyles.textS),
            Text(formatRubles(item.price), style: AppTextStyles.textMSemibold),
          ],
        ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.item, required this.onProduct});

  final DetailItem item;
  final ValueChanged<String> onProduct;

  @override
  Widget build(BuildContext context) {
    final route = productRoute(item.url);
    final open = route == null ? null : () => onProduct(route);
    final fade = item.faded ? 0.4 : 1.0;
    final status = item.status;
    final price = AppTextStyles.textM.copyWith(
      fontVariations: const [FontVariation.weight(500)],
      decoration: item.refund ? TextDecoration.lineThrough : null,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: [
        GestureDetector(
          onTap: open,
          child: Opacity(
            opacity: fade,
            child: SizedBox(
              width: AppSpacing.orderItemW,
              height: AppSpacing.orderItemH,
              child: AppImage(item.pictureUrl),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              Opacity(
                opacity: fade,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s4,
                  children: [
                    GestureDetector(
                      onTap: open,
                      child: Text(
                        item.name.toUpperCase(),
                        style: AppTextStyles.textS,
                      ),
                    ),
                    if (item.article != null) _Article(article: item.article!),
                    GestureDetector(
                      onTap: open,
                      child: Text(
                        [
                          item.color,
                          item.size,
                        ].whereType<String>().join(' • ').toUpperCase(),
                        style: _secondary,
                      ),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: AppSpacing.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!item.outOfStock)
                    Opacity(
                      opacity: fade,
                      child: Wrap(
                        spacing: AppSpacing.s4,
                        children: [
                          Text(formatRubles(item.price), style: price),
                          if (item.showBasePrice)
                            Text(
                              formatRubles(item.basePrice),
                              style: AppTextStyles.cardPriceOld.copyWith(
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (item.refund && status != null)
                    Text(
                      status.toUpperCase(),
                      style: AppTextStyles.textMSemibold.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  if (item.noStock)
                    const Text(
                      AppText.unavailable,
                      style: AppTextStyles.textMSemibold,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Article extends StatefulWidget {
  const _Article({required this.article});

  final String article;

  @override
  State<_Article> createState() => _ArticleState();
}

class _ArticleState extends State<_Article> {
  var _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.article));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _copy,
      behavior: HitTestBehavior.opaque,
      child: Wrap(
        spacing: AppSpacing.s4,
        children: [
          Text(
            '${AppText.articleLead}${widget.article}'.toUpperCase(),
            style: _secondary,
          ),
          if (_copied) const Text(AppText.copied, style: AppTextStyles.textS),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context) {
    final first = detail.shipments.first;
    final gift = detail.giftCard;
    final totals = totalsOf(detail.shipments);
    final name = [
      first.firstName,
      first.lastName,
    ].whereType<String>().join(' ');
    final card = [
      first.cardSystem,
      first.cardName == null ? null : '**${first.cardName}',
    ].whereType<String>().join(' ');
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppSpacing.s24),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s24,
        AppSpacing.s20,
        AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
      ),
      color: AppColors.backgroundSecondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Block(
            gift
                ? AppText.orderSender
                : first.online
                ? AppText.orderRecipient
                : AppText.orderBuyer,
            [first.email, name.isEmpty ? null : name, first.phone],
          ),
          if (gift) ...[
            _Block(AppText.orderRecipient, [
              first.giftEmail,
              first.giftFio,
              first.giftPhone,
            ]),
            _Block(AppText.giftDate, [first.giftDate]),
          ],
          Text(
            (first.paymentTitle ?? AppText.payment).toUpperCase(),
            style: AppTextStyles.textMSemibold,
          ),
          const SizedBox(height: AppSpacing.s4),
          _Line(first.paymentStatus ?? '', card.isEmpty ? null : card),
          const SizedBox(height: AppSpacing.s16),
          _Line(
            '${AppText.goods} ${totals.quantity} ${AppText.pieces}',
            totals.price == 0 ? null : formatRubles(totals.price),
          ),
          if (totals.discount != 0)
            _Line(AppText.discount, '– ${formatRubles(totals.discount)}'),
          if (first.online && !gift)
            _Line(
              AppText.deliveryCost,
              totals.delivery == 0
                  ? AppText.freeDelivery
                  : formatRubles(totals.delivery),
            ),
          if (totals.giftCardPayed != 0)
            _Line(AppText.giftPayment, formatRubles(totals.giftCardPayed)),
          _Line(
            AppText.total,
            totals.total == 0 ? null : formatRubles(totals.total),
            style: AppTextStyles.textMSemibold,
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block(this.title, this.lines);

  final String title;
  final List<String?> lines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: AppTextStyles.textMSemibold),
          const SizedBox(height: AppSpacing.s4),
          for (final line in lines.whereType<String>())
            Text(line, style: AppTextStyles.textM),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.style = AppTextStyles.textM});

  final String label;
  final String? value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(label, style: style)),
        if (value != null) Text(value!, style: style),
      ],
    );
  }
}

Future<T?> _sheet<T>(BuildContext context, String title, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: const Color(0x4D000000),
    backgroundColor: AppColors.backgroundBase,
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AppSpacing.navBarHeight,
            child: Padding(
              padding: _inset,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title.toUpperCase(),
                      style: AppTextStyles.textM.copyWith(
                        fontVariations: const [FontVariation.weight(500)],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close, size: 24),
                  ),
                ],
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: _inset.copyWith(bottom: AppSpacing.s24),
              child: child,
            ),
          ),
        ],
      ),
    ),
  );
}

class _CancelSheet extends StatefulWidget {
  const _CancelSheet();

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  static const _reasons = [...AppText.cancelReasons, AppText.cancelOther];
  final _other = TextEditingController();
  int? _picked;

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    final other = picked == _reasons.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Text(AppText.cancelSubtitle, style: AppTextStyles.textM),
        for (var i = 0; i < _reasons.length; i++)
          GestureDetector(
            onTap: () => setState(() => _picked = i),
            behavior: HitTestBehavior.opaque,
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                Icon(
                  i == picked
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 20,
                ),
                Expanded(child: Text(_reasons[i], style: AppTextStyles.textM)),
              ],
            ),
          ),
        if (other)
          AppTextField(hint: AppText.cancelOtherHint, controller: _other),
        AppButton(
          label: AppText.send,
          expand: true,
          onPressed: picked == null
              ? null
              : () =>
                    Navigator.of(context)
                        .pop(other ? _other.text : _reasons[picked]),
        ),
      ],
    );
  }
}

class _BankSheet extends StatefulWidget {
  const _BankSheet({
    required this.price,
    required this.banks,
    required this.onBank,
  });

  final String price;
  final List<SbpBank> banks;
  final ValueChanged<SbpBank> onBank;

  @override
  State<_BankSheet> createState() => _BankSheetState();
}

class _BankSheetState extends State<_BankSheet> {
  final _query = TextEditingController();
  var _all = false;

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final needle = _query.text.trim().toLowerCase();
    final shown = (_all ? widget.banks : widget.banks.take(6))
        .where((bank) => bank.name.toLowerCase().contains(needle))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        Text(widget.price, style: AppTextStyles.h2),
        if (_all) AppTextField(hint: AppText.search, controller: _query),
        for (final bank in shown)
          GestureDetector(
            onTap: () => widget.onBank(bank),
            behavior: HitTestBehavior.opaque,
            child: Container(
              color: AppColors.backgroundSecondary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s8,
              ),
              child: Row(
                spacing: AppSpacing.s8,
                children: [
                  Expanded(
                    child: Text(
                      bank.name,
                      style: AppTextStyles.textM.copyWith(
                        fontVariations: const [FontVariation.weight(500)],
                      ),
                    ),
                  ),
                  AppImage(
                    bank.logo,
                    width: 40,
                    height: 40,
                    placeholder: const SizedBox.square(dimension: 40),
                  ),
                ],
              ),
            ),
          ),
        if (widget.banks.isNotEmpty)
          GestureDetector(
            onTap: () => setState(() {
              _all = !_all;
              _query.clear();
            }),
            behavior: HitTestBehavior.opaque,
            child: Container(
              color: AppColors.backgroundSecondary,
              margin: const EdgeInsets.only(top: AppSpacing.s16),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _all ? AppText.popularBanks : AppText.otherBank,
                      style: AppTextStyles.textMSemibold,
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
