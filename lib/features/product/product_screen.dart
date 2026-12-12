import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_back_bar.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../core/widgets/app_tab_bar.dart';
import '../../core/widgets/app_tooltip.dart';
import '../../core/widgets/photo_ink.dart';
import '../../web_pages.dart';
import '../cart/basket.dart';
import '../cart/basket_controller.dart';
import '../cart/basket_mark.dart';
import '../cart/wishlist_controller.dart';
import '../cart/wish_heart.dart';
import '../cart/size_sheet.dart';
import 'fitting.dart';
import 'fitting_sheet.dart';
import 'product_controller.dart';
import 'product_info.dart';
import 'product_page.dart';
import 'stock_subscribe.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  var _live = false;

  /// Fresh product each time this route is shown again. The open page
  /// stays until that response arrives.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen = ModalRoute.isCurrentOf(context) != false;
    if (onScreen == _live) return;
    _live = onScreen;
    if (!onScreen) return;
    final product = productProvider(widget.code);
    if (!ref.read(product.exists)) return;
    if (!ref.read(product).hasValue) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
      ref.read(product.notifier).reload().ignore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productProvider(widget.code));
    return product.when(
      loading: () => _withBack(const Center(child: AppLoader())),
      error: (error, _) => _withBack(
        AppErrorState(
          message: error is ApiException
              ? error.message
              : AppText.requestFailed,
          onRetry: () => ref.invalidate(productProvider(widget.code)),
        ),
      ),
      data: (page) => _ProductBody(code: widget.code, page: page),
    );
  }

  Widget _withBack(Widget child) => ColoredBox(
    color: AppColors.backgroundBase,
    child: Column(
      children: [
        AppBackBar(
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        Expanded(child: child),
      ],
    ),
  );
}

class _ProductBody extends ConsumerStatefulWidget {
  const _ProductBody({required this.code, required this.page});

  final String code;
  final ProductPage page;

  @override
  ConsumerState<_ProductBody> createState() => _ProductBodyState();
}

class _ProductBodyState extends ConsumerState<_ProductBody> {
  final _look = GlobalKey();
  String? _notice;

  /// Shown only after an add on this visit. Reopening the page offers add again.
  var _added = false;
  var _pastPhoto = false;
  var _photoEdge = double.infinity;
  var _slide = 0;

  @override
  Widget build(BuildContext context) {
    final details = widget.page.details;
    final hint = ref.watch(cartHintProvider);
    final slides = details.slides;
    final index = slides.isEmpty ? 0 : _slide.clamp(0, slides.length - 1);
    final current = slides.isEmpty ? null : slides[index];
    final photoUrl = current == null || current.video ? null : current.url;
    final bar = MediaQuery.paddingOf(context).top + AppSpacing.navBarHeight;
    // Photo has left the bar once its bottom reaches the bar's bottom.
    _photoEdge = MediaQuery.sizeOf(context).width / _galleryAspect - bar;
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.axis != Axis.vertical) {
                      return false;
                    }
                    final past = notification.metrics.pixels >= _photoEdge;
                    if (past != _pastPhoto) setState(() => _pastPhoto = past);
                    return false;
                  },
                  child: AppRefresh(
                    onRefresh: () => refreshPage(
                      ref,
                      () => ref
                          .read(productProvider(widget.code).notifier)
                          .reload(),
                    ),
                    child: ListView(
                      physics: appRefreshPhysics,
                      children: [
                        _Gallery(
                          slides: slides,
                          index: index,
                          onIndex: (value) {
                            if (_slide != value) setState(() => _slide = value);
                          },
                          lookTitle: _lookTitle(),
                          onLook: _scrollToLook,
                          fittingCode: details.fitting ? widget.code : null,
                          onTryOn: _tryOn,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s40,
                            AppSpacing.s40,
                            AppSpacing.s40,
                            0,
                          ),
                          child: _Description(details: details),
                        ),
                        const SizedBox(height: AppSpacing.s40),
                        ProductInfo(code: widget.code, details: details),
                        for (final (i, rail) in widget.page.rails.indexed) ...[
                          const SizedBox(height: AppSpacing.s40),
                          _Rail(
                            key: i == _lookIndex ? _look : null,
                            rail: rail,
                            onAdd: _addFromRail,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.s24),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _ProductHeader(
                    solid: _pastPhoto,
                    photoUrl: _pastPhoto ? null : photoUrl,
                    count: ref.watch(basketCountProvider),
                    showCart: _pastPhoto || hint != null,
                    onBack: () => context.pop(),
                    onCart: () => context.go('/cart'),
                  ),
                ),
                if (hint != null)
                  Positioned(
                    // Tail center sits under the cart icon: 8px padding + 22px
                    // to the icon center, minus 20px to the tail center.
                    top: bar,
                    right: 10,
                    child: IgnorePointer(
                      child: AppTooltip(
                        key: const Key('cart-added-tip'),
                        message: hint,
                        tail: TooltipTail.up,
                        align: TooltipAlign.end,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (ref.watch(fittingProvider).toast case final toast?)
            FitToast(
              message: toast,
              onSee: () => openFittingResult(context, ref, onAdd: _add),
              onDismiss: () =>
                  ref.read(fittingProvider.notifier).dismissToast(),
            ),
          _ActionBar(
            details: details,
            notice: _notice,
            inCart: _added,
            favorite: ref.watch(
              favoriteIdsProvider.select((s) => _saved(details, s.value)),
            ),
            onAdd: details.canBuy || _canSubscribe(details) ? _add : null,
            onCart: () => context.go('/cart'),
            onFavorite: _favorite,
          ),
        ],
      ),
    );
  }

  bool _saved(ProductDetails details, List<int>? ids) {
    if (ids == null) return false;
    final color = details.colors
        .where((item) => item.selected && item.productId != null)
        .firstOrNull;
    final id = color?.productId;
    return id != null && ids.contains(id);
  }

  int get _lookIndex =>
      widget.page.rails.indexWhere((rail) => rail.title == AppText.wholeLook);

  String? _lookTitle() => _lookIndex < 0 ? null : AppText.wholeLook;

  Future<void> _tryOn() => startFitting(context, ref, widget.code, onAdd: _add);

  bool _canSubscribe(ProductDetails details) {
    if (details.sizes.isNotEmpty) return true;
    return details.colors.any((color) => color.productId != null);
  }

  int? _colorId(ProductDetails details) {
    final color = details.colors
        .where((item) => item.selected && item.productId != null)
        .firstOrNull;
    return color?.productId ?? details.colors.firstOrNull?.productId;
  }

  Future<void> _add() async {
    final details = widget.page.details;
    if (details.sizes.isEmpty) {
      final id = _colorId(details);
      if (id == null) return;
      if (!details.canBuy) {
        await showStockSubscribe(context, productId: id, sizeName: '');
        return;
      }
      await _addedSheet(id, '');
      return;
    }
    final id = await showSizeSheet(context, [
      for (final size in details.sizes)
        SizeOption(
          id: size.id,
          name: size.name,
          available: size.available,
          note: size.note,
        ),
    ], onChart: _openSizes);
    if (!mounted || id == null) return;
    final size = details.sizes.where((item) => item.id == id).firstOrNull;
    await _addedSheet(id, size?.name ?? '');
  }

  /// Already loaded blocks. The sheet opens only for style ideas or the outfit.
  Future<void> _addedSheet(int id, String size) async {
    if (!await _send(id) || !mounted) return;
    setState(() => _added = true);
    final rail = addedRail(widget.page.rails);
    if (rail == null || !mounted) return;
    final details = widget.page.details;
    final selected = details.colors.where((item) => item.selected);
    final color = selected.isEmpty
        ? (details.colors.isEmpty ? '' : details.colors.first.name)
        : selected.first.name;
    await showAddedSheet(
      context,
      AddedLine(
        image: details.flatImage ?? details.images.firstOrNull,
        color: color,
        size: size,
        rail: rail,
      ),
    );
  }

  void _openSizes() {
    Navigator.pop(context);
    showSizeChart(context, widget.page.details.fit);
  }

  /// False when the add did not land. The notice is the server message.
  Future<bool> _send(int id) async {
    await ref.read(smallBasketProvider.notifier).add(id);
    if (!mounted) return false;
    final notice = ref.read(smallBasketProvider).value?.notice;
    setState(() => _notice = notice);
    return notice == null;
  }

  Future<void> _favorite() async {
    final color = widget.page.details.colors
        .where((item) => item.selected && item.productId != null)
        .firstOrNull;
    final id = color?.productId;
    if (id == null) return;
    try {
      await ref.read(favoriteIdsProvider.notifier).toggle(id);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _notice = error.message);
    }
  }

  Future<void> _addFromRail(RailItem item) async {
    final id = await showSizeSheet(context, [
      for (final size in item.sizes)
        SizeOption(
          id: size.id,
          name: size.name,
          available: size.available,
          note: size.note,
        ),
    ]);
    if (!mounted || id == null) return;
    final pending = startMayLike(ref, item.code);
    if (!await _send(id) || !mounted) return;
    final size = item.sizes.where((option) => option.id == id).firstOrNull;
    await showAddedSheet(
      context,
      AddedLine(
        image: item.flatImage ?? item.image,
        color: item.color,
        size: size?.name ?? '',
        code: item.code,
      ),
      pending: pending,
    );
  }

  void _scrollToLook() {
    final target = _look.currentContext;
    if (target == null) return;
    final box = target.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    final scroll = Scrollable.maybeOf(target);
    if (viewport == null || scroll == null) return;
    final reveal = viewport.getOffsetToReveal(box, 0).offset;
    final bar = MediaQuery.paddingOf(context).top + AppSpacing.navBarHeight;
    final position = scroll.position;
    position.animateTo(
      (reveal - bar).clamp(0.0, position.maxScrollExtent),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }
}

const _galleryAspect = 402 / 684;

class _ProductHeader extends StatelessWidget {
  const _ProductHeader({
    required this.solid,
    required this.photoUrl,
    required this.count,
    required this.showCart,
    required this.onBack,
    required this.onCart,
  });

  final bool solid;
  final String? photoUrl;
  final int count;
  final bool showCart;
  final VoidCallback onBack;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    const logoInk = ColorFilter.mode(AppColors.textPrimary, BlendMode.srcIn);
    Widget back(Color color) => Semantics(
      button: true,
      label: AppText.back,
      child: _IconHit(
        onPressed: onBack,
        child: SvgPicture.asset(
          'assets/icons/product_back.svg',
          width: 24,
          height: 24,
          colorFilter: photoInkFilter(color),
        ),
      ),
    );
    Widget cartIcon(Color color) => Semantics(
      button: true,
      label: AppText.cart,
      child: _IconHit(
        onPressed: onCart,
        child: CartMark(count: count, color: color),
      ),
    );
    Widget toned({
      required PhotoSpot spot,
      required Widget Function(Color color) child,
    }) {
      final url = photoUrl;
      if (solid || url == null || url.isEmpty) {
        return child(AppColors.textPrimary);
      }
      return PhotoInk(
        urls: [url],
        spot: spot,
        frameAspect: _galleryAspect,
        fallback: AppColors.textPrimary,
        builder: (context, color) => child(color),
      );
    }

    final bar = SafeArea(
      bottom: false,
      child: SizedBox(
        height: AppSpacing.navBarHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: toned(spot: PhotoSpot.topLeft, child: back),
              ),
              if (solid)
                SvgPicture.asset(
                  'assets/icons/logo.svg',
                  key: const Key('product-header-logo'),
                  colorFilter: logoInk,
                ),
              if (showCart)
                Align(
                  alignment: Alignment.centerRight,
                  child: toned(spot: PhotoSpot.topRight, child: cartIcon),
                ),
            ],
          ),
        ),
      ),
    );
    if (!solid) return bar;
    return ColoredBox(
      key: const Key('product-header'),
      color: AppColors.backgroundBase,
      child: bar,
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.slides,
    required this.index,
    required this.onIndex,
    required this.lookTitle,
    required this.onLook,
    required this.onTryOn,
    this.fittingCode,
  });

  final List<ProductSlide> slides;
  final int index;
  final ValueChanged<int> onIndex;
  final String? lookTitle;
  final VoidCallback onLook;
  final String? fittingCode;
  final VoidCallback onTryOn;

  @override
  Widget build(BuildContext context) {
    final current = slides.isEmpty
        ? null
        : slides[index.clamp(0, slides.length - 1)];
    final url = current == null || current.video ? null : current.url;
    final urls = [?url];
    final code = fittingCode;
    warmPhotoTones([
      for (final slide in slides)
        if (!slide.video) slide.url,
    ], frameAspect: _galleryAspect);
    return AspectRatio(
      aspectRatio: _galleryAspect,
      child: ColoredBox(
        color: AppColors.backgroundSecondary,
        child: Stack(
          children: [
            if (slides.isEmpty)
              const SizedBox.expand()
            else
              PageView(
                onPageChanged: onIndex,
                children: [
                  for (final slide in slides)
                    if (slide.video)
                      _VideoSlide(slide.url)
                    else
                      AppImage(
                        slide.url,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                ],
              ),
            if (code != null)
              Positioned(
                left: AppSpacing.s20,
                bottom: AppSpacing.s16,
                child: PhotoInk(
                  urls: urls,
                  spot: PhotoSpot.bottomLeft,
                  frameAspect: _galleryAspect,
                  fallback: AppColors.textInversion,
                  builder: (context, ink) =>
                      TryOnLink(code: code, onPressed: onTryOn, color: ink),
                ),
              ),
            if (lookTitle != null)
              Positioned(
                right: AppSpacing.s20,
                bottom: AppSpacing.s16,
                child: PhotoInk(
                  urls: urls,
                  spot: PhotoSpot.bottomRight,
                  frameAspect: _galleryAspect,
                  fallback: AppColors.textInversion,
                  builder: (context, ink) => TextButton(
                    onPressed: onLook,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      foregroundColor: ink,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                      ),
                    ),
                    child: Text(
                      lookTitle!.toUpperCase(),
                      style: AppTextStyles.caption.copyWith(
                        color: ink,
                        fontVariations: const [FontVariation.weight(500)],
                        decoration: TextDecoration.underline,
                        decorationColor: ink,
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

/// Muted looping video; the grey box shows until it is ready or if it fails.
class _VideoSlide extends StatefulWidget {
  const _VideoSlide(this.url);

  final String url;

  @override
  State<_VideoSlide> createState() => _VideoSlideState();
}

class _VideoSlideState extends State<_VideoSlide> {
  late final VideoPlayerController _controller;
  var _ready = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _start();
  }

  Future<void> _start() async {
    try {
      await _controller.initialize();
      await _controller.setVolume(0);
      await _controller.setLooping(true);
      await _controller.play();
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      // Stay on the grey box.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const ColoredBox(color: AppColors.backgroundSecondary);
    }
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox.fromSize(
          size: _controller.value.size,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({required this.details});

  final ProductDetails details;

  @override
  Widget build(BuildContext context) {
    final article = details.article;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (details.description.isNotEmpty)
          Text(details.description, style: AppTextStyles.textS),
        if (article.isNotEmpty) ...[
          if (details.description.isNotEmpty)
            const SizedBox(height: AppSpacing.s4),
          Text('${AppText.article} $article', style: AppTextStyles.textS),
        ],
      ],
    );
  }
}

const _railCardWidth = 310.0;
const _railPhoto = 165 / 216;

class _Rail extends StatelessWidget {
  const _Rail({super.key, required this.rail, required this.onAdd});

  final ProductRail rail;
  final ValueChanged<RailItem> onAdd;

  @override
  Widget build(BuildContext context) {
    final line =
        AppTextStyles.cardNameXs.fontSize! * AppTextStyles.cardNameXs.height!;
    final height =
        _railCardWidth / _railPhoto +
        AppSpacing.s8 +
        line * 2 +
        AppSpacing.s2 +
        AppSpacing.s16;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Text(rail.title.toUpperCase(), style: AppTextStyles.buttonS),
        ),
        const SizedBox(height: AppSpacing.s20),
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            itemCount: rail.items.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.s20),
            itemBuilder: (context, index) {
              final item = rail.items[index];
              return _RailCard(item: item, onAdd: () => onAdd(item));
            },
          ),
        ),
      ],
    );
  }
}

class _RailCard extends ConsumerWidget {
  const _RailCard({required this.item, required this.onAdd});

  final RailItem item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canAdd = item.sizes.isNotEmpty;
    final inCart = basketHasAny(ref.watch(cartOfferIdsProvider), [
      item.productId,
      for (final size in item.sizes) size.id,
    ]);
    final old = item.oldPrice;
    final showOld = old != null && item.price != null && old != item.price;
    return SizedBox(
      width: _railCardWidth,
      child: GestureDetector(
        onTap: item.code == null
            ? null
            : () => context.push('/product/${item.code}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: _railPhoto,
              child: ColoredBox(
                color: AppColors.backgroundSecondary,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.image != null)
                      AppImage(
                        item.image,
                        placeholder: const SizedBox.shrink(),
                      ),
                    if (item.badges.isNotEmpty)
                      Positioned(
                        left: AppSpacing.s12,
                        top: AppSpacing.s12,
                        child: PhotoLabels(
                          labels: item.badges,
                          url: item.image,
                          frameAspect: _railPhoto,
                        ),
                      ),
                    if (item.productId case final id?)
                      Positioned(
                        top: AppSpacing.s8,
                        right: AppSpacing.s8,
                        child: WishHeart(
                          productId: id,
                          imageUrl: item.image,
                          frameAspect: _railPhoto,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardNameXs,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Row(
                        children: [
                          Text(
                            item.price == null ? '' : formatRubles(item.price!),
                            style: AppTextStyles.cardNameXs,
                          ),
                          if (showOld) ...[
                            const SizedBox(width: AppSpacing.s4),
                            Text(
                              formatRubles(old),
                              style: AppTextStyles.cardNameXs.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: AppColors.textPrimaryDisabled,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (canAdd || inCart)
                  BasketAddButton(
                    key: Key('rail-add-${item.code}'),
                    inCart: inCart,
                    onPressed: onAdd,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.details,
    required this.notice,
    required this.inCart,
    required this.favorite,
    required this.onAdd,
    required this.onCart,
    required this.onFavorite,
  });

  final ProductDetails details;
  final String? notice;
  final bool inCart;
  final bool favorite;
  final VoidCallback? onAdd;
  final VoidCallback onCart;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    final bottom = inset > AppSpacing.s40 ? inset : AppSpacing.s40;
    final selected = details.colors.where((color) => color.selected);
    final colorName = selected.isEmpty
        ? (details.colors.isEmpty ? '' : details.colors.first.name)
        : selected.first.name;
    final old = details.oldPrice;
    final price = details.price;
    final showOld = old != null && price != null && old > price;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.backgroundBase,
        border: Border(top: BorderSide(color: AppColors.controlBorder)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s12,
          AppSpacing.s20,
          bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (details.labels.isNotEmpty) ...[
                        Text(
                          details.labels.first.toUpperCase(),
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: AppSpacing.s2),
                      ],
                      Text(
                        details.name.toUpperCase(),
                        style: AppTextStyles.textS,
                      ),
                      if (price != null) ...[
                        const SizedBox(height: AppSpacing.s2),
                        Row(
                          children: [
                            Text(
                              formatRubles(price),
                              style: AppTextStyles.cardNameS.copyWith(
                                fontVariations: const [
                                  FontVariation.weight(600),
                                ],
                              ),
                            ),
                            if (showOld) ...[
                              const SizedBox(width: AppSpacing.s8),
                              Text(
                                formatRubles(old),
                                style: AppTextStyles.cardNameS.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              if (details.discount != null) ...[
                                const SizedBox(width: AppSpacing.s4),
                                Text(
                                  '-${details.discount}%',
                                  style: AppTextStyles.cardNameS,
                                ),
                              ],
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (details.colors.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          for (final color in details.colors)
                            _Swatch(
                              color: color,
                              onTap: color.selected || color.code == null
                                  ? null
                                  : () =>
                                        context.push('/product/${color.code}'),
                            ),
                        ],
                      ),
                      if (colorName.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          colorName.toUpperCase(),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ],
                  ),
              ],
            ),
            if (!details.canBuy && details.unavailableText.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(details.unavailableText, style: AppTextStyles.textS),
            ],
            if (notice != null) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(notice!, style: AppTextStyles.textS),
            ],
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: _BarButton(
                    label: details.canBuy && inCart
                        ? AppText.goCart
                        : AppText.addToCart,
                    onPressed: onAdd == null
                        ? null
                        : details.canBuy && inCart
                        ? onCart
                        : onAdd,
                  ),
                ),
                const SizedBox(width: AppSpacing.s4),
                _IconHit(
                  onPressed: onFavorite,
                  filled: true,
                  child: favorite
                      ? const Icon(
                          Icons.favorite,
                          size: 16,
                          color: AppColors.textPrimary,
                        )
                      : SvgPicture.asset(
                          'assets/icons/product_heart.svg',
                          width: 17,
                          height: 15,
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, this.onTap});

  final ProductColor color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hex = parseHexColor(color.hex);
    return GestureDetector(
      key: color.code == null ? null : Key('color-${color.code}'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s2),
          decoration: BoxDecoration(
            border: Border.all(
              color: color.selected
                  ? AppColors.controlPrimary
                  : AppColors.backgroundBase,
            ),
          ),
          child: ColoredBox(
            color: hex ?? AppColors.backgroundSecondary,
            child: const SizedBox.square(dimension: 12),
          ),
        ),
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        backgroundColor: AppColors.controlTertiary,
        disabledBackgroundColor: AppColors.controlTertiaryDisabled,
        foregroundColor: AppColors.textPrimary,
        disabledForegroundColor: AppColors.textPrimaryDisabled,
        shape: const RoundedRectangleBorder(),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label.toUpperCase(), style: AppTextStyles.buttonS),
    );
  }
}

class _IconHit extends StatelessWidget {
  const _IconHit({
    required this.onPressed,
    required this.child,
    this.filled = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: filled ? AppColors.controlTertiary : null,
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const RoundedRectangleBorder(),
        ),
        icon: child,
      ),
    );
  }
}
