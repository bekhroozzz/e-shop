import 'dart:async';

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
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../core/widgets/app_tab_bar.dart';
import '../../core/widgets/app_tooltip.dart';
import '../../core/widgets/photo_ink.dart';
import '../../core/widgets/product_card.dart';
import '../../web_pages.dart';
import '../catalog/card_media.dart';
import '../catalog/catalog_controller.dart';
import '../catalog/catalog_query.dart';
import '../city/city_picker.dart';
import '../product/stock_subscribe.dart';
import 'basket.dart';
import 'basket_controller.dart';
import 'basket_mark.dart';
import 'size_sheet.dart';
import 'wishlist.dart';
import 'wishlist_controller.dart';
import 'wish_heart.dart';

part 'wishlist_tab.dart';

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
  var _city = false;
  var _choose = false;
  var _cityGen = 0;
  var _chooseGen = 0;
  Timer? _cityTimer;
  Timer? _chooseTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (_onScreen && !onScreen) _openRouteTab();
    if (onScreen == _onScreen) return;
    final opened = onScreen && !_onScreen;
    setState(() => _onScreen = onScreen);
    if (!onScreen) {
      _stopCity();
    } else if (opened) {
      _armCity();
    }
    _onTabs();
  }

  @override
  void dispose() {
    _cityTimer?.cancel();
    _chooseTimer?.cancel();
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
    if (live) {
      _armChoose();
    } else {
      _stopChoose();
    }
    if (!live || !ref.read(basketProvider.exists)) return;
    final current = ref.read(basketProvider);
    if (!current.hasValue) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_onScreen || _wishlist) return;
      ref.read(basketProvider.notifier).reload();
    });
  }

  /// Fresh favorites and wishlist each time the wishlist tab is shown again.
  /// What is already on screen stays until those responses arrive.
  void _onWishlistShown() {
    final live = _onScreen && _wishlist;
    if (live == _wishLive) return;
    _wishLive = live;
    if (!live || !ref.read(wishlistProvider.exists)) return;
    if (!ref.read(wishlistProvider).hasValue) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_onScreen || !_wishlist) return;
      ref.refresh(favoriteIdsProvider.future).ignore();
      ref.refresh(wishlistProvider.future).ignore();
    });
  }

  /// The pin is on the header both tabs share, so a tab change does not repeat it.
  void _armCity() {
    final gen = ++_cityGen;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || gen != _cityGen || !_onScreen) return;
      _cityTimer?.cancel();
      setState(() => _city = true);
      _cityTimer = Timer(cartTipHold, () {
        if (!mounted || gen != _cityGen) return;
        setState(() => _city = false);
      });
    });
  }

  void _stopCity() {
    _cityGen++;
    _cityTimer?.cancel();
    if (!_city) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _city) setState(() => _city = false);
    });
  }

  void _armChoose() {
    final gen = ++_chooseGen;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || gen != _chooseGen || !_cartLive) return;
      _chooseTimer?.cancel();
      setState(() => _choose = true);
      _chooseTimer = Timer(cartTipHold, () {
        if (!mounted || gen != _chooseGen) return;
        setState(() => _choose = false);
      });
    });
  }

  void _stopChoose() {
    _chooseGen++;
    _chooseTimer?.cancel();
    if (!_choose) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _choose) setState(() => _choose = false);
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
    final city = ref.watch(cityProvider.select((item) => item.name));
    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        if (_city) _stopCity();
        if (_choose) _stopChoose();
        return false;
      },
      child: ColoredBox(
        color: AppColors.backgroundBase,
        child: Stack(
          children: [
            Column(
              children: [
                _Bar(collapsed: hidden, onLocation: () => showCities(context)),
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
                      if (_wishlist != wishlist) {
                        setState(() => _wishlist = wishlist);
                      }
                      _onTabs();
                    },
                    children: [
                      _Basket(
                        live: _onScreen && !_wishlist,
                        tips: _choose,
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
            if (_city && city.isNotEmpty)
              Positioned(
                // Pin center is 42px in. The tail center is 20px into the bubble.
                top:
                    MediaQuery.paddingOf(context).top + AppSpacing.navBarHeight,
                left: 22,
                child: IgnorePointer(
                  child: AppTooltip(
                    key: const Key('cart-city-tip'),
                    message: city,
                    tail: TooltipTail.up,
                    align: TooltipAlign.start,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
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
    required this.tips,
    required this.bottom,
    required this.promo,
    required this.promoOpen,
    required this.onPromo,
    required this.onApply,
  });

  final bool live;
  final bool tips;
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
          );
        }
        final chosen = [
          for (final line in view.lines)
            if (line.selected) line,
        ].length;
        final available = view.available;
        BasketLine? unchecked;
        for (final line in available) {
          if (!line.selected) {
            unchecked = line;
            break;
          }
        }
        final canCheckout = available.any((line) => line.selected);
        final syncing = ref.watch(basketSyncingProvider);
        return Column(
          children: [
            Expanded(
              child: AppRefresh(
                onRefresh: () => refreshShared(ref),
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
                    for (var i = 0; i < available.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == available.length - 1
                              ? AppSpacing.s40
                              : AppSpacing.s16,
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _Line(line: available[i]),
                            if (tips &&
                                unchecked?.basketId == available[i].basketId)
                              const Positioned(
                                left: 8,
                                top: 0,
                                child: FractionalTranslation(
                                  translation: Offset(0, -1),
                                  child: IgnorePointer(
                                    child: AppTooltip(
                                      key: Key('cart-choose-tip'),
                                      message: AppText.chooseProduct,
                                      tail: TooltipTail.down,
                                      align: TooltipAlign.start,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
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
                    ? () => openCheckout(
                        context,
                        ref.read(apiSessionProvider),
                        flush: ref.read(basketProvider.notifier).flush,
                      )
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
/// [flush] sends cart edits still waiting, so checkout reads the same cart.
Future<void> openCheckout(
  BuildContext context,
  ApiSession session, {
  Future<void> Function()? flush,
}) async {
  await flush?.call();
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
  final notifier = ref.read(basketProvider.notifier);
  try {
    final ids = <int>[];
    for (final line in chosen) {
      final id = await _favoriteId(ref, line);
      if (id == null) {
        notifier.note(AppText.requestFailed);
        return;
      }
      ids.add(id);
    }
    await ref.read(favoriteIdsProvider.notifier).add(ids);
  } on ApiException catch (error) {
    notifier.note(error.message);
    return;
  }
  for (final line in chosen) {
    notifier.remove(line.basketId);
  }
}

/// The favorite call wants the color id, the same one the product page sends.
Future<int?> _favoriteId(WidgetRef ref, BasketLine line) async {
  final code = line.code;
  if (code != null) {
    final id = await ref.read(cartColorIdProvider.notifier).resolve(code);
    if (id != null) return id;
  }
  final mapped = cartFavoriteId(
    offerId: line.productId,
    code: line.code,
    wishes: ref.read(wishlistProvider).value,
  );
  if (mapped != line.productId) return mapped;
  return null;
}

Future<void> _toggleFavorite(
  BuildContext context,
  WidgetRef ref,
  BasketLine line,
) async {
  final basket = ref.read(basketProvider.notifier);
  try {
    final id = await _favoriteId(ref, line);
    if (!context.mounted) return;
    if (id == null) {
      basket.note(AppText.requestFailed);
      return;
    }
    await ref.read(favoriteIdsProvider.notifier).toggle(id);
  } on ApiException catch (error) {
    if (!context.mounted) return;
    basket.note(error.message);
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

class _Line extends ConsumerStatefulWidget {
  const _Line({required this.line});

  final BasketLine line;

  @override
  ConsumerState<_Line> createState() => _LineState();
}

class _LineState extends ConsumerState<_Line> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final code = widget.line.code;
      if (code != null) ref.read(cartColorIdProvider.notifier).ensure(code);
    });
  }

  BasketLine get line => widget.line;

  @override
  Widget build(BuildContext context) {
    final options = [
      line.color,
      line.size,
    ].where((part) => part.isNotEmpty).join(' • ');
    final wishes = ref.watch(wishlistProvider).value;
    final colorId = line.code == null
        ? null
        : ref.watch(cartColorIdProvider)[line.code];
    final savedId =
        colorId ??
        cartFavoriteId(
          offerId: line.productId,
          code: line.code,
          wishes: wishes,
        );
    final saved = ref.watch(
      favoriteIdsProvider.select((ids) => ids.value?.contains(savedId)),
    );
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
                      GestureDetector(
                        onTap: () => showStockSubscribe(
                          context,
                          productId: line.productId,
                          sizeName: line.size,
                        ),
                        child: Text(
                          AppText.notifyStock,
                          style: AppTextStyles.textS.copyWith(
                            decoration: TextDecoration.underline,
                          ),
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
                          key: Key('cart-heart-${line.basketId}'),
                          onTap: () => _toggleFavorite(context, ref, line),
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
    final image = AppImage(line.picture);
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

class _Empty extends ConsumerWidget {
  const _Empty({
    required this.bottom,
    required this.icon,
    required this.message,
  });

  final double bottom;
  final String icon;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppRefresh(
      onRefresh: () => refreshShared(ref),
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
            child: AppButton(
              label: AppText.goCatalog,
              view: AppButtonView.border,
              small: true,
              expand: true,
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
    final canAdd = item.sizes.isNotEmpty;
    final inCart = basketHasAny(ref.watch(cartOfferIdsProvider), [
      item.id,
      for (final size in item.sizes) size.id,
    ]);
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
                child: AppImage(
                  productImage(item),
                  placeholder: const SizedBox.shrink(),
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
              if (canAdd || inCart)
                BasketAddButton(
                  inCart: inCart,
                  onPressed: () => _add(context, ref),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final item = card.linkedProducts.first;
    await addProductSizes(
      context,
      ref,
      catalogSizes(item),
      line: AddedLine(
        image: flatCardImage(item),
        color: item.color.name,
        code: item.code,
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.collapsed, required this.onLocation});

  final bool collapsed;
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
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null && !loading;
    final foreground = disabled
        ? AppColors.textInversionDisabled
        : AppColors.textInversion;
    final background = disabled
        ? AppColors.controlPrimaryDisabled
        : AppColors.controlPrimary;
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
          shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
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
