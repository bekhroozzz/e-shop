import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/api/generated/catalog/models/linked_products.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../core/widgets/app_tab_bar.dart';
import '../../core/widgets/product_card.dart';
import '../../web_pages.dart';
import '../catalog/catalog_controller.dart';
import '../catalog/catalog_query.dart';
import '../product/product_info.dart';
import 'basket.dart';
import 'basket_controller.dart';
import 'size_sheet.dart';
import 'wishlist.dart';
import 'wishlist_controller.dart';

const _chrome = Duration(milliseconds: 220);

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key, this.wishlist = false});

  final bool wishlist;

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  late var _wishlist = widget.wishlist;
  late final _pages = PageController(initialPage: widget.wishlist ? 1 : 0);
  var _promoOpen = false;
  final _promo = TextEditingController();
  var _onScreen = false;
  var _cartLive = false;
  var _wishLive = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (_onScreen && !onScreen) _openRouteTab();
    if (onScreen == _onScreen) return;
    setState(() => _onScreen = onScreen);
    _onTabs();
  }

  @override
  void dispose() {
    _promo.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _show(bool wishlist) {
    if (_wishlist == wishlist) return;
    setState(() => _wishlist = wishlist);
    _pages.animateToPage(
      wishlist ? 1 : 0,
      duration: _chrome,
      curve: Curves.easeOut,
    );
    _onTabs();
  }

  void _onTabs() {
    _onCartShown();
    _onWishlistShown();
  }

  /// Fresh `GET /api/basket/full` each time the cart tab is shown again.
  /// The list already on screen stays until that response arrives.
  void _onCartShown() {
    final live = _onScreen && !_wishlist;
    if (live == _cartLive) return;
    _cartLive = live;
    if (!live || !ref.read(basketProvider.exists)) return;
    final current = ref.read(basketProvider);
    if (!current.hasValue) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_onScreen || _wishlist) return;
      ref.read(basketProvider.notifier).reload();
    });
  }

  /// Fresh favorites each time the wishlist tab is shown again.
  /// Ids already on screen stay until that response arrives, and the
  /// list follows them.
  void _onWishlistShown() {
    final live = _onScreen && _wishlist;
    if (live == _wishLive) return;
    _wishLive = live;
    if (!live || !ref.read(wishlistProvider.exists)) return;
    if (!ref.read(wishlistProvider).hasValue) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_onScreen || !_wishlist) return;
      ref.refresh(favoriteIdsProvider.future).ignore();
    });
  }

  void _openRouteTab() {
    final page = widget.wishlist ? 1 : 0;
    final here = _pages.hasClients ? _pages.page : page.toDouble();
    if (_wishlist == widget.wishlist && here == page) return;
    if (_wishlist != widget.wishlist) {
      setState(() => _wishlist = widget.wishlist);
    }
    if (_pages.hasClients) _pages.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(shellReselectProvider, (previous, next) {
      _openRouteTab();
      _onTabs();
    });
    final hidden = ref.watch(chromeHiddenProvider);
    final bottom = _navInset(context, hidden);
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          _Bar(
            collapsed: hidden,
            title: _wishlist ? AppText.wishlist : AppText.cart,
            onLocation: () => showCities(context),
          ),
          ClipRect(
            child: AnimatedAlign(
              alignment: Alignment.topCenter,
              heightFactor: hidden ? 0 : 1,
              duration: _chrome,
              curve: Curves.easeOut,
              child: IgnorePointer(
                ignoring: hidden,
                child: _Tabs(
                  wishlist: _wishlist,
                  onCart: () => _show(false),
                  onWishlist: () => _show(true),
                ),
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (index) {
                final wishlist = index == 1;
                if (_wishlist != wishlist) setState(() => _wishlist = wishlist);
                _onTabs();
              },
              children: [
                _Basket(
                  live: _onScreen && !_wishlist,
                  bottom: bottom,
                  promo: _promo,
                  promoOpen: _promoOpen,
                  onPromo: () => setState(() => _promoOpen = true),
                  onApply: () {
                    ref
                        .read(basketProvider.notifier)
                        .applyPromo(_promo.text.trim());
                  },
                ),
                _Wishlist(bottom: bottom),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _refreshCart(WidgetRef ref) {
  return Future.wait([
    refreshShared(ref),
    ref.read(basketProvider.notifier).reload(),
  ]);
}

/// Space the floating pill occupies, plus the 16px gap on the checkout button.
double _navInset(BuildContext context, bool hidden) {
  final safe = MediaQuery.paddingOf(context).bottom;
  if (hidden) return safe > AppSpacing.s20 ? safe : AppSpacing.s20;
  final nav = safe > 0 ? safe : AppSpacing.tabBarBottom;
  return AppSpacing.s16 + AppSpacing.tabBarHeight + nav;
}

class _Basket extends ConsumerWidget {
  const _Basket({
    required this.live,
    required this.bottom,
    required this.promo,
    required this.promoOpen,
    required this.onPromo,
    required this.onApply,
  });

  final bool live;
  final double bottom;
  final TextEditingController promo;
  final bool promoOpen;
  final VoidCallback onPromo;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!live && !ref.read(basketProvider.exists)) {
      return const SizedBox.shrink();
    }
    final basket = ref.watch(basketProvider);
    return basket.when(
      skipLoadingOnRefresh: true,
      skipError: true,
      loading: () => const Center(child: AppLoader()),
      error: (error, _) => AppErrorState(
        message: error is ApiException ? error.message : AppText.requestFailed,
        onRetry: () => ref.invalidate(basketProvider),
      ),
      data: (view) {
        if (view.isEmpty) {
          return _Empty(
            bottom: bottom,
            icon: 'assets/icons/tab_cart.svg',
            message: AppText.cartEmpty,
            cart: true,
          );
        }
        final chosen = [
          for (final line in view.lines)
            if (line.selected) line,
        ].length;
        final canCheckout = view.available.any((line) => line.selected);
        final syncing = ref.watch(basketSyncingProvider);
        return Column(
          children: [
            Expanded(
              child: AppRefresh(
                onRefresh: () => _refreshCart(ref),
                child: ListView(
                  physics: appRefreshPhysics,
                  padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                  children: [
                    if (view.notice != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s20,
                          AppSpacing.s20,
                          AppSpacing.s20,
                          0,
                        ),
                        child: Text(view.notice!, style: AppTextStyles.textS),
                      ),
                    _SelectRow(
                      chosen: chosen,
                      onAll: () {
                        final every = view.lines.every((line) => line.selected);
                        ref.read(basketProvider.notifier).selectAll(!every);
                      },
                      onMove: chosen == 0
                          ? null
                          : () => _moveSelected(ref, view),
                    ),
                    for (var i = 0; i < view.available.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == view.available.length - 1
                              ? AppSpacing.s40
                              : AppSpacing.s16,
                        ),
                        child: _Line(line: view.available[i]),
                      ),
                    if (view.unavailable.isNotEmpty) ...[
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.controlBorder,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s20,
                          AppSpacing.s20,
                          AppSpacing.s20,
                          AppSpacing.s20,
                        ),
                        child: Text(
                          AppText.unavailable.toUpperCase(),
                          style: AppTextStyles.buttonS,
                        ),
                      ),
                      for (final line in view.unavailable)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.s16,
                          ),
                          child: _Line(line: line),
                        ),
                    ],
                    _Summary(
                      view: view,
                      promo: promo,
                      promoOpen: promoOpen,
                      onPromo: onPromo,
                      onApply: onApply,
                    ),
                    const _Novelties(),
                  ],
                ),
              ),
            ),
            AnimatedPadding(
              duration: _chrome,
              curve: Curves.easeOut,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.s20,
                0,
                AppSpacing.s20,
                bottom,
              ),
              child: _WideButton(
                label: AppText.goCheckout,
                loading: syncing,
                onPressed: canCheckout && !syncing
                    ? () => openCheckout(context, ref.read(apiSessionProvider))
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A guest is sent through phone auth. Checkout opens only after a token.
Future<void> openCheckout(BuildContext context, ApiSession session) async {
  final jwt = await session.readJwt();
  if (!context.mounted) return;
  if (jwt == null || jwt.isEmpty) {
    final signedIn = await context.push<bool>('/auth?road=cart');
    if (signedIn != true || !context.mounted) return;
  }
  context.push('/checkout');
}

Future<void> _moveSelected(WidgetRef ref, BasketView view) async {
  final chosen = [
    for (final line in view.lines)
      if (line.selected) line,
  ];
  if (chosen.isEmpty) return;
  try {
    await ref.read(favoriteIdsProvider.notifier).add([
      for (final line in chosen) line.productId,
    ]);
  } on ApiException catch (error) {
    ref.read(basketProvider.notifier).note(error.message);
    return;
  }
  final notifier = ref.read(basketProvider.notifier);
  for (final line in chosen) {
    notifier.remove(line.basketId);
  }
}

class _SelectRow extends StatelessWidget {
  const _SelectRow({
    required this.chosen,
    required this.onAll,
    required this.onMove,
  });

  final int chosen;
  final VoidCallback onAll;
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final moveStyle = AppTextStyles.textS.copyWith(
      color: onMove == null
          ? AppColors.textPrimaryDisabled
          : AppColors.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s20,
        AppSpacing.s20,
        AppSpacing.s16,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAll,
            behavior: HitTestBehavior.opaque,
            child: Text(
              AppText.selectAll.toUpperCase(),
              style: AppTextStyles.textS,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onMove,
            behavior: HitTestBehavior.opaque,
            child: Text(
              '${AppText.moveToWishlist} ($chosen)'.toUpperCase(),
              style: moveStyle,
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends ConsumerWidget {
  const _Line({required this.line});

  final BasketLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = [
      line.color,
      line.size,
    ].where((part) => part.isNotEmpty).join(' • ');
    final saved = ref
        .watch(favoriteIdsProvider)
        .value
        ?.contains(line.productId);
    final muted = line.canBuy
        ? AppColors.textPrimary
        : AppColors.textPrimaryDisabled;
    final meta = line.canBuy
        ? AppColors.textSecondary
        : AppColors.textPrimaryDisabled;
    final open = line.code == null
        ? null
        : () => context.push('/product/${line.code}');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Check(
            checked: line.selected && line.canBuy,
            enabled: line.canBuy,
            onTap: () => ref
                .read(basketProvider.notifier)
                .setSelected(line.basketId, !line.selected),
          ),
          const SizedBox(width: AppSpacing.s4),
          GestureDetector(
            onTap: open,
            child: _Photo(line: line),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.s8),
              child: SizedBox(
                height: 140,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: open,
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  line.name.toUpperCase(),
                                  style: _name.copyWith(color: muted),
                                ),
                              ),
                              if (!line.canBuy)
                                GestureDetector(
                                  onTap: () => ref
                                      .read(basketProvider.notifier)
                                      .remove(line.basketId),
                                  child: SvgPicture.asset(
                                    'assets/icons/trash.svg',
                                    width: 16,
                                    height: 16,
                                  ),
                                ),
                            ],
                          ),
                          if (line.article.isNotEmpty || options.isNotEmpty)
                            const SizedBox(height: AppSpacing.s8),
                          if (line.article.isNotEmpty)
                            Text(
                              '${AppText.article} ${line.article}'
                                  .toUpperCase(),
                              style: _meta.copyWith(color: meta),
                            ),
                          if (options.isNotEmpty)
                            Text(
                              options.toUpperCase(),
                              style: _meta.copyWith(color: meta),
                            ),
                        ],
                      ),
                    ),
                    if (line.canBuy) ...[
                      const SizedBox(height: AppSpacing.s8),
                      _Counter(line: line),
                    ],
                    const Spacer(),
                    if (line.canBuy &&
                        line.limit != null &&
                        line.quantity >= line.limit!)
                      Text(AppText.lastPiece, style: AppTextStyles.buttonS),
                    if (!line.canBuy)
                      Text(
                        AppText.notifyStock,
                        style: AppTextStyles.textS.copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    const SizedBox(height: AppSpacing.s2),
                    Row(
                      children: [
                        if (line.canBuy)
                          Text(
                            formatRubles(line.price),
                            style: AppTextStyles.textS.copyWith(
                              fontVariations: const [FontVariation.weight(600)],
                            ),
                          ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () async {
                            try {
                              await ref
                                  .read(favoriteIdsProvider.notifier)
                                  .toggle(line.productId);
                            } on ApiException catch (error) {
                              ref
                                  .read(basketProvider.notifier)
                                  .note(error.message);
                            }
                          },
                          child: saved == true
                              ? const Icon(
                                  Icons.favorite,
                                  size: 16,
                                  color: AppColors.textPrimary,
                                )
                              : SvgPicture.asset(
                                  'assets/icons/product_heart.svg',
                                  width: 16,
                                  height: 16,
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _name = TextStyle(
  fontFamily: AppTextStyles.family,
  fontSize: 8,
  height: 12 / 8,
  fontVariations: [FontVariation.weight(500)],
  color: AppColors.textPrimary,
);

const _meta = TextStyle(
  fontFamily: AppTextStyles.family,
  fontSize: 8,
  height: 12 / 8,
  fontVariations: [FontVariation.weight(400)],
  color: AppColors.textSecondary,
);

class _Photo extends StatelessWidget {
  const _Photo({required this.line});

  final BasketLine line;

  @override
  Widget build(BuildContext context) {
    final image = line.picture.isEmpty
        ? const ColoredBox(color: AppColors.backgroundSecondary)
        : Image.network(
            line.picture,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const ColoredBox(color: AppColors.backgroundSecondary),
          );
    return SizedBox(
      width: 100,
      height: 140,
      child: ColoredBox(
        color: AppColors.backgroundSecondary,
        child: line.canBuy ? image : Opacity(opacity: 0.4, child: image),
      ),
    );
  }
}

class _Counter extends ConsumerWidget {
  const _Counter({required this.line});

  final BasketLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(basketProvider.notifier);
    final limit = line.limit;
    final drop = line.quantity > 1
        ? () => notifier.setQuantity(line.basketId, line.quantity - 1)
        : () => notifier.remove(line.basketId);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.controlBorder),
      ),
      child: SizedBox(
        width: 86,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            children: [
              GestureDetector(
                key: Key('cart-minus-${line.basketId}'),
                onTap: drop,
                child: SvgPicture.asset(
                  line.quantity > 1
                      ? 'assets/icons/minus.svg'
                      : 'assets/icons/trash.svg',
                  width: 16,
                  height: 16,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  '${line.quantity}',
                  style: AppTextStyles.textM,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              GestureDetector(
                key: Key('cart-plus-${line.basketId}'),
                onTap: limit != null && line.quantity >= limit
                    ? null
                    : () => notifier.setQuantity(
                        line.basketId,
                        line.quantity + 1,
                      ),
                child: SvgPicture.asset(
                  'assets/icons/product_plus.svg',
                  width: 16,
                  height: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.view,
    required this.promo,
    required this.promoOpen,
    required this.onPromo,
    required this.onApply,
  });

  final BasketView view;
  final TextEditingController promo;
  final bool promoOpen;
  final VoidCallback onPromo;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    var units = 0;
    var goods = 0;
    var pay = 0;
    for (final line in view.available) {
      if (!line.selected) continue;
      units += line.quantity;
      goods += line.basePrice * line.quantity;
      pay += line.price * line.quantity;
    }
    final discount = goods - pay;
    final total = view.sum ?? pay;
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
            Text(
              AppText.yourOrder.toUpperCase(),
              style: AppTextStyles.textMSemibold,
            ),
            const SizedBox(height: AppSpacing.s16),
            _MoneyRow(
              label: '${AppText.goods}: $units ${AppText.pieces}',
              value: formatRubles(goods),
            ),
            if (discount > 0) ...[
              const SizedBox(height: AppSpacing.s4),
              _MoneyRow(
                label: AppText.discount,
                value: '– ${formatRubles(discount)}',
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.controlBorder,
            ),
            if (promoOpen)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: promo,
                        style: AppTextStyles.textM,
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: AppText.enterPromo,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onApply,
                      child: const Padding(
                        padding: EdgeInsets.all(AppSpacing.s8),
                        child: Text('OK', style: AppTextStyles.textS),
                      ),
                    ),
                  ],
                ),
              )
            else
              GestureDetector(
                onTap: onPromo,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s32,
                    vertical: AppSpacing.s8,
                  ),
                  child: Text(
                    AppText.enterPromo.toUpperCase(),
                    style: AppTextStyles.buttonM,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.controlBorder,
            ),
            if (view.promoError != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s8),
                child: Text(view.promoError!, style: AppTextStyles.textS),
              ),
            const SizedBox(height: AppSpacing.s16),
            Row(
              children: [
                Text(
                  AppText.total.toUpperCase(),
                  style: AppTextStyles.textMSemibold,
                ),
                const Spacer(),
                Text(formatRubles(total), style: AppTextStyles.textMSemibold),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            const _Consent(),
          ],
        ),
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTextStyles.textM)),
        Text(value, style: AppTextStyles.textM),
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
    ..onTap = () => _page(context, AppText.offer, '/offer/');
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => _page(context, AppText.privacy, '/privacy-policy/');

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

void _page(BuildContext context, String title, String path) {
  context.push(
    Uri(
      path: '/webview',
      queryParameters: {'title': title, 'path': path},
    ).toString(),
  );
}

class _Wishlist extends ConsumerWidget {
  const _Wishlist({required this.bottom});

  final double bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(wishlistProvider);
    final empty = _Empty(
      bottom: bottom,
      icon: 'assets/icons/tab_favorites.svg',
      message: AppText.wishlistEmpty,
    );
    return list.when(
      skipLoadingOnReload: true,
      skipError: true,
      loading: () => const Center(child: AppLoader()),
      error: (error, _) => AppErrorState(
        message: error is ApiException ? error.message : AppText.requestFailed,
        onRetry: () => ref.invalidate(favoriteIdsProvider),
      ),
      data: (items) {
        if (items.isEmpty) return empty;
        return AppRefresh(
          onRefresh: () => refreshShared(ref),
          child: ListView(
            physics: appRefreshPhysics,
            padding: EdgeInsets.only(bottom: bottom),
            children: [
              for (var i = 0; i < items.length; i += 2)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.s20),
                  child: Row(
                    children: [
                      Expanded(child: _WishCard(item: items[i])),
                      const SizedBox(width: AppSpacing.s20),
                      Expanded(
                        child: i + 1 < items.length
                            ? _WishCard(item: items[i + 1])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WishCard extends ConsumerWidget {
  const _WishCard({required this.item});

  final WishItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: item.code == null
          ? null
          : () => context.push('/product/${item.code}'),
      child: Stack(
        children: [
          ProductCard(
            name: item.name,
            price: item.price == null ? '' : formatRubles(item.price!),
            oldPrice: item.oldPrice == null || item.oldPrice == item.price
                ? null
                : formatRubles(item.oldPrice!),
            badges: item.badges,
            image: item.image == null
                ? null
                : Image.network(
                    item.image!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(color: AppColors.backgroundSecondary),
                  ),
          ),
          Positioned(
            right: 0,
            bottom: AppSpacing.s12,
            child: GestureDetector(
              onTap: () async {
                try {
                  await ref.read(favoriteIdsProvider.notifier).remove([
                    item.id,
                  ]);
                } on ApiException {
                  // The card stays when the delete does not land.
                }
              },
              child: const Icon(
                Icons.check,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends ConsumerWidget {
  const _Empty({
    required this.bottom,
    required this.icon,
    required this.message,
    this.cart = false,
  });

  final double bottom;
  final String icon;
  final String message;
  final bool cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppRefresh(
      onRefresh: () => cart ? _refreshCart(ref) : refreshShared(ref),
      child: ListView(
        physics: appRefreshPhysics,
        padding: EdgeInsets.only(bottom: bottom),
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
                icon,
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  AppColors.textPrimary,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            message.toUpperCase(),
            style: AppTextStyles.textS,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: _WideButton(
              label: AppText.goCatalog,
              border: true,
              onPressed: () => context.go('/catalog'),
            ),
          ),
          const SizedBox(height: AppSpacing.s40),
          const _Novelties(),
        ],
      ),
    );
  }
}

class _Novelties extends ConsumerWidget {
  const _Novelties();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final popular = ref.watch(popularProvider);
    return popular.maybeWhen(
      data: (products) {
        final cards = [
          for (final card in products)
            if (card.linkedProducts.isNotEmpty) card,
        ];
        if (cards.isEmpty) return const SizedBox.shrink();
        final width = MediaQuery.sizeOf(context).width * 310 / 402;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              child: Text(
                AppText.novelties.toUpperCase(),
                style: AppTextStyles.buttonS,
              ),
            ),
            const SizedBox(height: AppSpacing.s20),
            SizedBox(
              height: width * 216 / 165 + 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
                itemCount: cards.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: AppSpacing.s20),
                itemBuilder: (context, index) =>
                    _Novelty(card: cards[index], width: width),
              ),
            ),
          ],
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _Novelty extends ConsumerWidget {
  const _Novelty({required this.card, required this.width});

  final LinkedProducts card;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = card.linkedProducts.first;
    final canAdd = item.sizes.any((size) => size.available);
    final open = item.code == null
        ? null
        : () => context.push('/product/${item.code}');
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: open,
            child: AspectRatio(
              aspectRatio: 165 / 216,
              child: ColoredBox(
                color: AppColors.backgroundSecondary,
                child: Image.network(
                  productImage(item) ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: open,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _meta.copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Row(
                        children: [
                          Text(
                            item.price == null ? '' : formatRubles(item.price!),
                            style: _meta.copyWith(color: AppColors.textPrimary),
                          ),
                          if (item.oldPrice != null &&
                              item.oldPrice != item.price) ...[
                            const SizedBox(width: AppSpacing.s4),
                            Text(
                              formatRubles(item.oldPrice!),
                              style: _meta.copyWith(
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (canAdd)
                GestureDetector(
                  onTap: () => _add(context, ref),
                  child: SvgPicture.asset(
                    'assets/icons/product_plus.svg',
                    width: 16,
                    height: 16,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final item = card.linkedProducts.first;
    final id = await showSizeSheet(context, [
      for (final size in item.sizes)
        SizeOption(
          id: size.id,
          name: size.name,
          available: size.available,
          note: size.availableText,
        ),
    ]);
    if (!context.mounted || id == null) return;
    await ref.read(smallBasketProvider.notifier).add(id);
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.collapsed,
    required this.title,
    required this.onLocation,
  });

  final bool collapsed;
  final String title;
  final VoidCallback onLocation;

  @override
  Widget build(BuildContext context) {
    const ink = ColorFilter.mode(AppColors.textPrimary, BlendMode.srcIn);
    return SafeArea(
      bottom: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: collapsed
              ? const Border(bottom: BorderSide(color: AppColors.controlBorder))
              : null,
        ),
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
                    behavior: HitTestBehavior.opaque,
                    onTap: onLocation,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/pin.svg',
                          colorFilter: ink,
                        ),
                      ),
                    ),
                  ),
                ),
                if (collapsed)
                  Text(
                    title.toUpperCase(),
                    style: AppTextStyles.textM.copyWith(
                      fontVariations: const [FontVariation.weight(500)],
                    ),
                  )
                else
                  SvgPicture.asset('assets/icons/logo.svg', colorFilter: ink),
                Align(
                  alignment: Alignment.centerRight,
                  child: Semantics(
                    button: true,
                    label: AppText.share,
                    child: SvgPicture.asset('assets/icons/share.svg'),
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

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.wishlist,
    required this.onCart,
    required this.onWishlist,
  });

  final bool wishlist;
  final VoidCallback onCart;
  final VoidCallback onWishlist;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Tab(
          icon: 'assets/icons/tab_cart.svg',
          label: AppText.cart,
          selected: !wishlist,
          onPressed: onCart,
        ),
        _Tab(
          icon: 'assets/icons/tab_favorites.svg',
          label: AppText.wishlist,
          selected: wishlist,
          onPressed: onWishlist,
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected
                    ? AppColors.controlPrimary
                    : AppColors.controlBorder,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  icon,
                  width: 16,
                  height: 16,
                  colorFilter: const ColorFilter.mode(
                    AppColors.textPrimary,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: AppSpacing.s4),
                Text(label.toUpperCase(), style: AppTextStyles.textS),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({
    required this.checked,
    required this.enabled,
    required this.onTap,
  });

  final bool checked;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 16,
        height: 16,
        child: Center(
          child: Container(
            width: 12,
            height: 12,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1),
              border: Border.all(
                color: enabled
                    ? AppColors.textPrimary
                    : AppColors.controlBorder,
              ),
            ),
            child: checked
                ? SvgPicture.asset(
                    'assets/icons/check.svg',
                    width: 12,
                    height: 12,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _WideButton extends StatelessWidget {
  const _WideButton({
    required this.label,
    required this.onPressed,
    this.border = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool border;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null && !loading;
    final foreground = border
        ? (disabled ? AppColors.textPrimaryDisabled : AppColors.textPrimary)
        : (disabled
              ? AppColors.textInversionDisabled
              : AppColors.textInversion);
    final background = border
        ? AppColors.backgroundBase
        : (disabled
              ? AppColors.controlPrimaryDisabled
              : AppColors.controlPrimary);
    return AbsorbPointer(
      absorbing: loading,
      child: TextButton(
        onPressed: loading ? () {} : onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(background),
          foregroundColor: WidgetStatePropertyAll(foreground),
          overlayColor: const WidgetStatePropertyAll(Color(0x00000000)),
          splashFactory: NoSplash.splashFactory,
          elevation: const WidgetStatePropertyAll(0),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AppSpacing.s24, vertical: 12),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 40)),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              side: border
                  ? const BorderSide(color: AppColors.controlPrimary)
                  : BorderSide.none,
            ),
          ),
        ),
        child: loading
            ? AppLoader(size: 16, color: foreground)
            : Text(
                label.toUpperCase(),
                style: AppTextStyles.buttonS.copyWith(color: foreground),
              ),
      ),
    );
  }
}
