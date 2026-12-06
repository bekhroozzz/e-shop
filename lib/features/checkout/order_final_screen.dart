import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_config.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../web_pages.dart';
import 'order_final.dart';

class OrderFinalScreen extends ConsumerStatefulWidget {
  const OrderFinalScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderFinalScreen> createState() => _OrderFinalScreenState();
}

class _OrderFinalScreenState extends ConsumerState<OrderFinalScreen> {
  Timer? _clock;
  var _asked = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
    _expired();
  }

  void _expired() {
    if (!mounted || _asked) return;
    final data = ref.read(orderFinalProvider(widget.orderId)).asData?.value;
    if (data == null || !data.expired(DateTime.now())) {
      _asked = false;
      return;
    }
    _asked = true;
    ref.read(orderFinalProvider(widget.orderId).notifier).reload();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  Future<void> _pay(FinalShipment shipment) async {
    final link = shipment.paymentLink;
    if (link == null) return;
    final base = Uri.parse(AppConfig.apiBaseUrl);
    final target = Uri.tryParse(link);
    if (target != null && target.hasScheme && !opensInWebView(base, target)) {
      await launchUrl(target, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      final path = target == null || !target.hasScheme
          ? link
          : '${target.path}${target.hasQuery ? '?${target.query}' : ''}';
      await context.push(
        Uri(
          path: '/webview',
          queryParameters: {'title': AppText.pay, 'path': path},
        ).toString(),
      );
    }
    if (!mounted) return;
    await ref.read(orderFinalProvider(widget.orderId).notifier).reload();
  }

  void _open(String path) {
    context.push(
      Uri(
        path: '/webview',
        queryParameters: {'title': AppText.orders, 'path': path},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = ref.watch(orderFinalProvider(widget.orderId));
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: Column(
        children: [
          _Bar(onBack: _back),
          Expanded(
            child: order.when(
              loading: () => const Center(child: AppLoader()),
              error: (error, _) => AppErrorState(
                message: error is ApiException
                    ? error.message
                    : AppText.requestFailed,
                onRetry: () =>
                    ref.invalidate(orderFinalProvider(widget.orderId)),
              ),
              data: (data) => OrderFinalView(
                data: data,
                now: DateTime.now(),
                onExpired: _expired,
                onPay: _pay,
                onOrders: () {
                  final id = data.shipments.first.id;
                  if (id.isEmpty) return;
                  context.push('/orders/$id');
                },
                onCabinet: () => _open(
                  data.buttonLink.isEmpty
                      ? '/profile/orders/'
                      : data.buttonLink,
                ),
                onMail: () {
                  final email = data.email;
                  if (email == null) return;
                  launchUrl(Uri(scheme: 'mailto', path: email));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderFinalView extends StatefulWidget {
  const OrderFinalView({
    super.key,
    required this.data,
    required this.now,
    this.onExpired,
    required this.onPay,
    required this.onOrders,
    required this.onCabinet,
    required this.onMail,
  });

  final OrderFinal data;
  final DateTime now;
  final VoidCallback? onExpired;
  final ValueChanged<FinalShipment> onPay;
  final VoidCallback onOrders;
  final VoidCallback onCabinet;
  final VoidCallback onMail;

  @override
  State<OrderFinalView> createState() => _OrderFinalViewState();
}

class _OrderFinalViewState extends State<OrderFinalView> {
  late final TapGestureRecognizer _cabinet = TapGestureRecognizer()
    ..onTap = widget.onCabinet;
  late final TapGestureRecognizer _mail = TapGestureRecognizer()
    ..onTap = widget.onMail;

  @override
  void didUpdateWidget(OrderFinalView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _cabinet.onTap = widget.onCabinet;
    _mail.onTap = widget.onMail;
  }

  @override
  void dispose() {
    _cabinet.dispose();
    _mail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final now = widget.now;
    final split = data.splitNotice;
    return ListView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            AppSpacing.s24,
            AppSpacing.s20,
            0,
          ),
          child: _TitleText(data.titleAt(now)),
        ),
        const SizedBox(height: AppSpacing.s16),
        if (data.paymentError) ...[
          _Banner(
            error: true,
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.textS,
                children: [
                  const TextSpan(text: AppText.paymentDeclinedLead),
                  TextSpan(
                    text: AppText.paymentDeclinedWord,
                    style: AppTextStyles.textS.copyWith(
                      fontVariations: const [FontVariation.weight(500)],
                    ),
                  ),
                  const TextSpan(text: AppText.paymentDeclinedRest),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
        if (data.singlePay) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: AppButton(
              key: const Key('pay'),
              label: AppText.pay,
              small: true,
              expand: true,
              onPressed: () => widget.onPay(data.shipments.first),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: _Intro(email: data.email, cabinet: _cabinet, mail: _mail),
        ),
        if (split != null) ...[
          const SizedBox(height: AppSpacing.s24),
          _Banner(child: Text(split, style: AppTextStyles.textS)),
        ],
        for (final shipment in data.shipments) ...[
          const SizedBox(height: AppSpacing.s24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: _Shipment(
              shipment: shipment,
              now: now,
              showPay: !data.singlePay && shipment.canPay,
              onPay: () => widget.onPay(shipment),
              onExpired: widget.onExpired,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s40),
        _Summary(data: data, onOrders: widget.onOrders),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.onBack});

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
            child: Align(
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
          ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.email,
    required this.cabinet,
    required this.mail,
  });

  final String? email;
  final GestureRecognizer cabinet;
  final GestureRecognizer mail;

  @override
  Widget build(BuildContext context) {
    final link = AppTextStyles.textM.copyWith(
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: AppTextStyles.textM,
        children: [
          const TextSpan(text: AppText.orderInfoLead),
          TextSpan(
            text: AppText.orderInfoCabinet,
            style: link,
            recognizer: cabinet,
          ),
          if (email != null) ...[
            const TextSpan(text: AppText.orderInfoMail),
            TextSpan(text: email, style: link, recognizer: mail),
          ],
        ],
      ),
    );
  }
}

class _Shipment extends StatelessWidget {
  const _Shipment({
    required this.shipment,
    required this.now,
    required this.showPay,
    required this.onPay,
    this.onExpired,
  });

  final FinalShipment shipment;
  final DateTime now;
  final bool showPay;
  final VoidCallback onPay;
  final VoidCallback? onExpired;

  @override
  Widget build(BuildContext context) {
    final entrance = entranceLine(shipment);
    final schedule = scheduleLine(shipment, now);
    final notes = <String>[?shipment.workTime, ?entrance, ?schedule];
    final line = shipmentLine(shipment, now);
    return Column(
      key: Key('final-order-${shipment.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppText.order} №${shipment.id}'.toUpperCase(),
                    style: AppTextStyles.textMSemibold,
                  ),
                  if (line != null)
                    Text.rich(
                      TextSpan(
                        style: line.muted
                            ? AppTextStyles.textS.copyWith(
                                color: AppColors.textSecondary,
                              )
                            : _mediumS,
                        children: [
                          TextSpan(text: line.text.toUpperCase()),
                          if (line.timer != null && shipment.deadline != null)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: _PayClock(
                                deadline: shipment.deadline!,
                                onDone: onExpired,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (showPay) ...[
              const SizedBox(width: AppSpacing.s8),
              AppButton(
                key: Key('pay-${shipment.id}'),
                label: '${AppText.pay} ${formatRubles(shipment.totalPrice)}',
                small: true,
                onPressed: onPay,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        Text(shipment.deliveryName.toUpperCase(), style: _mediumS),
        if (shipment.pointName != null ||
            shipment.metro != null ||
            shipment.address.isNotEmpty ||
            notes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          if (shipment.pointName != null)
            Text(shipment.pointName!, style: AppTextStyles.textM),
          if (shipment.metro != null)
            Row(
              children: [
                Container(
                  width: AppSpacing.s8,
                  height: AppSpacing.s8,
                  decoration: BoxDecoration(
                    color: _metro(shipment.metroColor),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Text(shipment.metro!, style: AppTextStyles.textM),
                ),
              ],
            ),
          if (shipment.address.isNotEmpty)
            Text(shipment.address, style: AppTextStyles.textM),
          if (notes.isNotEmpty) Text(notes.join('\n'), style: _secondary),
        ],
        if (shipment.attention != null) ...[
          const SizedBox(height: AppSpacing.s16),
          _Banner(
            inset: true,
            child: Text(shipment.attention!, style: AppTextStyles.textS),
          ),
        ],
        if (shipment.photos.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s16),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final photo in shipment.photos)
                SizedBox(
                  width: AppSpacing.checkoutThumbW,
                  height: AppSpacing.checkoutThumbH,
                  child: Stack(
                    children: [
                      Positioned.fill(child: _Photo(url: photo.url)),
                      if (photo.quantity > 1)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: ColoredBox(
                            color: AppColors.backgroundSecondary,
                            child: SizedBox(
                              width: AppSpacing.s16,
                              child: Text(
                                '${photo.quantity}',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.textS.copyWith(
                                  fontVariations: const [
                                    FontVariation.weight(600),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.data, required this.onOrders});

  final OrderFinal data;
  final VoidCallback onOrders;

  @override
  Widget build(BuildContext context) {
    final loyalty = data.loyalty;
    final card = data.cardName;
    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20,
          vertical: AppSpacing.s24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (data.email != null ||
                data.buyerName != null ||
                data.phone != null) ...[
              Text(
                AppText.orderRecipient.toUpperCase(),
                style: AppTextStyles.textMSemibold,
              ),
              const SizedBox(height: AppSpacing.s4),
              if (data.email != null)
                Text(data.email!, style: AppTextStyles.textM),
              if (data.buyerName != null)
                Text(data.buyerName!, style: AppTextStyles.textM),
              if (data.phone != null)
                Text(formatOrderPhone(data.phone!), style: AppTextStyles.textM),
              const SizedBox(height: AppSpacing.s24),
            ],
            if (data.paymentTitle.isNotEmpty ||
                card != null ||
                loyalty != null) ...[
              Text(
                AppText.payment.toUpperCase(),
                style: AppTextStyles.textMSemibold,
              ),
              const SizedBox(height: AppSpacing.s4),
              if (card == null && loyalty != null)
                _Line(data.paymentTitle, bonusLabel(loyalty))
              else ...[
                if (data.paymentTitle.isNotEmpty || card != null)
                  _Line(data.paymentTitle, card ?? ''),
                if (loyalty != null)
                  _Line(AppText.bonusesToAdd, bonusLabel(loyalty)),
              ],
              const SizedBox(height: AppSpacing.s24),
            ],
            _Line(
              '${AppText.goods} ${data.itemCount} ${AppText.pieces}',
              formatRubles(data.goodsPrice),
            ),
            if (data.discount > 0)
              _Line(AppText.discount, '– ${formatRubles(data.discount)}'),
            _Line(
              AppText.deliveryCost,
              data.deliveryPrice == 0
                  ? AppText.orderFree
                  : formatRubles(data.deliveryPrice),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s4),
              child: _Line(
                AppText.total,
                formatRubles(data.totalPrice),
                strong: true,
              ),
            ),
            const SizedBox(height: AppSpacing.s24),
            AppButton(
              key: const Key('to-order'),
              label: AppText.toOrder,
              view: AppButtonView.secondary,
              small: true,
              expand: true,
              onPressed: onOrders,
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? AppTextStyles.textMSemibold : AppTextStyles.textM;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: style),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(value, style: style, textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.child, this.error = false, this.inset = false});

  final Widget child;
  final bool error;
  final bool inset;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: error ? AppColors.backgroundError : AppColors.backgroundSecondary,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: inset ? AppSpacing.s16 : AppSpacing.s20,
          vertical: AppSpacing.s16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Mark(),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark();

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

class _TitleText extends StatelessWidget {
  const _TitleText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      key: const Key('final-title'),
      style: AppTextStyles.h3,
    );
  }
}

class _PayClock extends StatefulWidget {
  const _PayClock({required this.deadline, this.onDone});

  final DateTime deadline;
  final VoidCallback? onDone;

  @override
  State<_PayClock> createState() => _PayClockState();
}

class _PayClockState extends State<_PayClock> {
  Timer? _clock;
  var _stopped = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final done = !widget.deadline.isAfter(DateTime.now());
    setState(() {});
    if (!done || _stopped) return;
    _stopped = true;
    _clock?.cancel();
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      ' ${timeLeft(widget.deadline, DateTime.now())}',
      key: Key('pay-clock-${widget.deadline.millisecondsSinceEpoch}'),
      style: _mediumS.copyWith(color: AppColors.error),
    );
  }
}

Color _metro(String? raw) {
  if (raw == null) return AppColors.textSecondary;
  var hex = raw.replaceFirst('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  final value = int.tryParse(hex, radix: 16);
  if (value == null) return AppColors.textSecondary;
  return Color(value);
}

final _mediumS = AppTextStyles.textS.copyWith(
  fontVariations: const [FontVariation.weight(500)],
);

final _secondary = AppTextStyles.textM.copyWith(color: AppColors.textSecondary);
