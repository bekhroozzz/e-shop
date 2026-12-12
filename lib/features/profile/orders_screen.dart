import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_refresh.dart';
import '../../web_pages.dart';
import 'orders.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: SafeArea(
        child: Column(
          children: [
            AppNavBar(
              title: AppText.myOrders,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/profile'),
            ),
            Expanded(
              child: orders.when(
                loading: () => const Center(child: AppLoader()),
                error: (error, _) => AppErrorState(
                  message: error is ApiException
                      ? error.message
                      : AppText.requestFailed,
                  onRetry: () => ref.invalidate(ordersProvider),
                ),
                data: (data) => OrdersView(
                  data: data,
                  onRefresh: () => refreshPage(
                    ref,
                    () => ref.read(ordersProvider.notifier).reload(),
                  ),
                  onMore: () => ref.read(ordersProvider.notifier).more(),
                  onTab: (tab) => ref.read(ordersProvider.notifier).open(tab),
                  onOpen: (order) => context.push(
                    '/orders/${order.accountNumber}?orderId=${order.id}',
                  ),
                  onPay: (order) => _pay(context, ref, order.paymentLink),
                  onCatalog: () => context.go('/catalog'),
                  onRetry: () => ref.read(ordersProvider.notifier).reload(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pay(BuildContext context, WidgetRef ref, String? link) async {
    if (link == null) return;
    try {
      await openPaymentLink(context, link);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppText.requestFailed)));
    }
    if (!context.mounted) return;
    await ref.read(ordersProvider.notifier).reload();
  }
}

class OrdersView extends StatelessWidget {
  const OrdersView({
    super.key,
    required this.data,
    required this.onRefresh,
    required this.onMore,
    required this.onTab,
    required this.onOpen,
    required this.onPay,
    required this.onCatalog,
    required this.onRetry,
  });

  final OrdersState data;
  final Future<void> Function() onRefresh;
  final VoidCallback onMore;
  final ValueChanged<String> onTab;
  final ValueChanged<OrderCard> onOpen;
  final ValueChanged<OrderCard> onPay;
  final VoidCallback onCatalog;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (data.tabs.isNotEmpty)
          _Tabs(tabs: data.tabs, current: data.tab, onTab: onTab),
        Expanded(
          child: data.tabs.length < 2
              ? _body()
              : _OrderPager(data: data, onTab: onTab, child: _body()),
        ),
      ],
    );
  }

  Widget _body() {
    if (data.loading) return const Center(child: AppLoader());
    final error = data.error;
    if (error != null && data.orders.isEmpty) {
      return AppErrorState(message: error, onRetry: onRetry);
    }
    if (data.orders.isEmpty) {
      return AppRefresh(
        onRefresh: onRefresh,
        child: ListView(
          physics: appRefreshPhysics,
          children: [_Empty(store: data.tab == storeTab, onCatalog: onCatalog)],
        ),
      );
    }
    return AppRefresh(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: appRefreshPhysics,
        itemCount: data.orders.length + (data.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == data.orders.length) {
            return _More(key: ValueKey(data.orders.length), onMore: onMore);
          }
          final order = data.orders[index];
          return _OrderTile(
            order: order,
            onOpen: () => onOpen(order),
            onPay: order.paymentLink == null ? null : () => onPay(order),
          );
        },
      ),
    );
  }
}

/// Horizontal swipe between the order tabs. The page being left stays
/// mounted so its list does not blank halfway through the gesture.
class _OrderPager extends StatefulWidget {
  const _OrderPager({
    required this.data,
    required this.onTab,
    required this.child,
  });

  final OrdersState data;
  final ValueChanged<String> onTab;
  final Widget child;

  @override
  State<_OrderPager> createState() => _OrderPagerState();
}

class _OrderPagerState extends State<_OrderPager> {
  late final PageController _pages;
  final _settled = <String, Widget>{};

  @override
  void initState() {
    super.initState();
    _pages = PageController(initialPage: _index(widget.data));
    _keep();
  }

  @override
  void didUpdateWidget(covariant _OrderPager old) {
    super.didUpdateWidget(old);
    _keep();
    if (old.data.tab == widget.data.tab || !_pages.hasClients) return;
    final index = _index(widget.data);
    final page = _pages.page ?? _pages.initialPage.toDouble();
    if (page.round() == index) return;
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  int _index(OrdersState data) {
    final index = data.tabs.indexWhere((tab) => tab.key == data.tab);
    return index < 0 ? 0 : index;
  }

  void _keep() {
    if (widget.data.loading) return;
    _settled[widget.data.tab] = widget.child;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.data.tabs;
    return PageView(
      controller: _pages,
      allowImplicitScrolling: true,
      onPageChanged: (index) {
        final key = tabs[index].key;
        if (key != widget.data.tab) widget.onTab(key);
      },
      children: [
        for (final tab in tabs)
          KeyedSubtree(
            key: ValueKey(tab.key),
            child: tab.key == widget.data.tab
                ? widget.child
                : _settled[tab.key] ?? const SizedBox.expand(),
          ),
      ],
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.tabs, required this.current, required this.onTab});

  final List<OrderTab> tabs;
  final String current;
  final ValueChanged<String> onTab;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.controlBorder)),
      ),
      child: Row(
        children: [
          for (final tab in tabs)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: tab.key == current ? null : () => onTab(tab.key),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: tab.key == current
                            ? AppColors.controlPrimary
                            : const Color(0x00000000),
                        width: 2,
                      ),
                    ),
                  ),
                  child: SizedBox(
                    height: 44,
                    child: Center(
                      child: Text(tab.name, style: AppTextStyles.textM),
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

class _OrderTile extends StatefulWidget {
  const _OrderTile({
    required this.order,
    required this.onOpen,
    required this.onPay,
  });

  final OrderCard order;
  final VoidCallback onOpen;
  final VoidCallback? onPay;

  @override
  State<_OrderTile> createState() => _OrderTileState();
}

class _OrderTileState extends State<_OrderTile> {
  var _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.order.accountNumber));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final number = order.online && order.accountNumber.isNotEmpty
        ? dashAccountNumber(order.accountNumber)
        : null;
    return GestureDetector(
      onTap: widget.onOpen,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20,
          vertical: AppSpacing.s24,
        ),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.controlBorder)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.statusName.toUpperCase(),
                    style: AppTextStyles.textMSemibold,
                  ),
                ),
                Text(
                  formatRubles(order.totalPrice),
                  style: AppTextStyles.textM,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.s4,
                    children: [
                      if (number != null)
                        GestureDetector(
                          onTap: _copy,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(number, style: _meta),
                              const SizedBox(width: AppSpacing.s4),
                              const Icon(
                                Icons.copy,
                                size: 12,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      if (_copied) const Text(AppText.copied, style: _meta),
                      if (number != null && order.dateLabel != null)
                        const Text('•', style: _meta),
                      if (order.dateLabel != null)
                        Text(order.dateLabel!, style: _meta),
                    ],
                  ),
                ),
                if (order.items.isNotEmpty)
                  Text('${order.items.length} ${AppText.pieces}', style: _meta),
              ],
            ),
            if (order.items.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s16),
              _Photos(order: order),
            ],
            if (widget.onPay != null) ...[
              const SizedBox(height: AppSpacing.s12),
              AppButton(
                label: AppText.pay,
                small: true,
                expand: true,
                onPressed: widget.onPay,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const _meta = TextStyle(
  fontFamily: AppTextStyles.family,
  fontSize: 12,
  height: 18 / 12,
  fontVariations: [FontVariation.weight(400)],
  color: AppColors.textSecondary,
);

class _Photos extends StatelessWidget {
  const _Photos({required this.order});

  final OrderCard order;

  @override
  Widget build(BuildContext context) {
    final shown = order.items.take(5).toList();
    final extra = order.items.length - shown.length;
    return Wrap(
      spacing: AppSpacing.s4,
      runSpacing: AppSpacing.s4,
      children: [
        for (final item in shown)
          Opacity(
            opacity: item.faded ? 0.4 : 1,
            child: _Photo(url: order.giftCard ? null : item.pictureUrl),
          ),
        if (extra > 0)
          ColoredBox(
            color: AppColors.backgroundSecondary,
            child: SizedBox(
              width: AppSpacing.orderThumbW,
              height: AppSpacing.orderThumbH,
              child: Center(
                child: Text(
                  '+$extra',
                  style: AppTextStyles.textS.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.orderThumbW,
      height: AppSpacing.orderThumbH,
      child: AppImage(url),
    );
  }
}

class _More extends StatefulWidget {
  const _More({super.key, required this.onMore});

  final VoidCallback onMore;

  @override
  State<_More> createState() => _MoreState();
}

class _MoreState extends State<_More> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onMore();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.s16),
      child: Center(child: AppLoader()),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.store, required this.onCatalog});

  final bool store;
  final VoidCallback onCatalog;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.s40),
          Center(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.s20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.controlPrimary),
              ),
              child: SvgPicture.asset(
                'assets/icons/profile_orders.svg',
                width: 24,
                height: 24,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            (store ? AppText.noStoreOrders : AppText.noOrders).toUpperCase(),
            style: AppTextStyles.textS,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s24),
          AppButton(
            label: AppText.goCatalog,
            view: AppButtonView.border,
            expand: true,
            onPressed: onCatalog,
          ),
        ],
      ),
    );
  }
}
