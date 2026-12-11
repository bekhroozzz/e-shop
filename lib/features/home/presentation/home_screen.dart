import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_error.dart';
import '../../../core/api/generated/catalog/models/product2.dart';
import '../../../core/api/generated/pages/models/collection_item.dart';
import '../../../core/api/generated/pages/models/linked_media_pair.dart';
import '../../../core/api/generated/pages/models/look_collection_item_second_animation.dart';
import '../../../core/api/generated/pages/models/look_collection_item_view.dart';
import '../../../core/api/generated/pages/models/main_page_slide.dart';
import '../../../core/api/generated/pages/models/media_with_padding_block_view_media.dart';
import '../../../core/api/generated/pages/models/page_blocks_item.dart';
import '../../../core/api/generated/pages/models/subscribe_block_image_mob_variant1_value.dart'
    as pics;
import '../../../core/api/generated/pages/models/two_photos_with_padding_block_view_padding.dart';
import '../../../core/format.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_image.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/widgets/home_header.dart';
import '../../../core/widgets/photo_ink.dart';
import '../../../core/widgets/product_card.dart';
import '../../../web_pages.dart';
import '../../cart/basket.dart';
import '../../cart/basket_controller.dart';
import '../../cart/basket_mark.dart';
import '../../cart/size_sheet.dart';
import '../../cart/wish_heart.dart';
import '../../catalog/catalog_query.dart'
    show catalogSection, flatCardImage, productImage;
import '../../city/city_picker.dart';
import 'home_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    return home.when(
      loading: () => const ColoredBox(
        color: AppColors.backgroundBase,
        child: Center(child: AppLoader()),
      ),
      error: (error, _) => ColoredBox(
        color: AppColors.backgroundBase,
        child: AppErrorState(
          message: error is ApiException
              ? error.message
              : AppText.requestFailed,
          onRetry: () => ref.invalidate(homeProvider),
        ),
      ),
      data: (page) {
        final blocks = page.blocks ?? const [];
        if (blocks.isEmpty) {
          return const ColoredBox(
            color: AppColors.backgroundBase,
            child: AppEmptyState(message: AppText.emptySample),
          );
        }
        return _HomePager(initial: page);
      },
    );
  }
}

class _HomePager extends ConsumerStatefulWidget {
  const _HomePager({required this.initial});

  final MainPageSlide initial;

  @override
  ConsumerState<_HomePager> createState() => _HomePagerState();
}

class _HomePagerState extends ConsumerState<_HomePager>
    with SingleTickerProviderStateMixin {
  late MainPageSlide _current = widget.initial;
  MainPageSlide? _leaving;
  int _direction = 1;
  bool _busy = false;
  final _ready = <int, Future<MainPageSlide>>{};
  late final AnimationController _motion;
  late final Animation<double> _eased;

  @override
  void initState() {
    super.initState();
    _keep(_current);
    _warm(_current);
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: homeSlideMs),
    );
    _eased = CurvedAnimation(
      parent: _motion,
      curve: const Cubic(0.45, 0, 0.15, 1),
    );
    _motion.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      setState(() => _leaving = null);
      _busy = false;
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _keep(MainPageSlide slide) {
    _ready[slide.page] = Future.value(slide);
  }

  Future<void> _reload() async {
    final page = _current.page;
    final fresh = ref.read(homeLoaderProvider)(page);
    await refreshShared(ref);
    try {
      final slide = await fresh;
      if (!mounted || _current.page != page) return;
      setState(() {
        _current = slide;
        _leaving = null;
      });
      _ready.clear();
      _keep(slide);
      _warm(slide);
    } on Exception {
      // The visible slide stays.
    }
  }

  /// Previous first, then next. Both start immediately and are reused on tap.
  void _warm(MainPageSlide slide) {
    _load(slide.previous.page);
    _load(slide.next.page);
  }

  Future<MainPageSlide> _load(int page) {
    final cached = _ready[page];
    if (cached != null) return cached;
    final future = ref.read(homeLoaderProvider)(page);
    _ready[page] = future;
    future.then(
      (_) {},
      onError: (Object _, StackTrace _) {
        if (identical(_ready[page], future)) _ready.remove(page);
      },
    );
    return future;
  }

  Future<void> _go(int direction) async {
    if (_busy || _leaving != null) return;
    final target = direction > 0 ? _current.next.page : _current.previous.page;
    _busy = true;
    try {
      final next = await _load(target);
      if (!mounted) return;
      _keep(next);
      _warm(next);
      setState(() {
        _leaving = _current;
        _current = next;
        _direction = direction;
      });
      _motion.value = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _motion.forward();
      });
    } catch (_) {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final moving = _leaving != null;
    final tone = _slideTone(_current);
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_leaving != null)
                  _placed(
                    _leaving!,
                    entering: false,
                    width: width,
                    moving: moving,
                  ),
                _placed(_current, entering: true, width: width, moving: moving),
              ],
            ),
          ),
          _HomeLogo(tone: tone),
        ],
      ),
    );
  }

  /// The slide body is built once. Each frame only moves its transform and
  /// the hero picture.
  Widget _placed(
    MainPageSlide slide, {
    required bool entering,
    required double width,
    required bool moving,
  }) {
    final direction = _direction;
    HomeSlideShift shiftAt(double t) => homeSlideShift(
      t: moving ? t : 1,
      direction: direction,
      entering: entering,
    );
    return AnimatedBuilder(
      animation: _eased,
      child: _SlideBody(
        slide: slide,
        parallax: _eased.drive(
          Animatable.fromCallback((t) => shiftAt(t).parallax * width),
        ),
        onPrevious: () => _go(-1),
        onNext: () => _go(1),
        onRefresh: _reload,
      ),
      builder: (context, body) {
        final shift = shiftAt(_eased.value);
        return IgnorePointer(
          ignoring: !entering || moving,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..translateByDouble(shift.x * width, 0, 0, 1)
              ..scaleByDouble(shift.scale, shift.scale, 1, 1),
            child: body,
          ),
        );
      },
    );
  }
}

/// Stays on screen while the page scrolls. The pin and menu stay in the list.
class _HomeLogo extends StatelessWidget {
  const _HomeLogo({this.tone});

  final _ToneTarget? tone;

  @override
  Widget build(BuildContext context) {
    Widget logo(Color ink) => SvgPicture.asset(
      'assets/icons/logo.svg',
      key: const ValueKey('home-logo'),
      colorFilter: photoInkFilter(ink),
    );
    final tone = this.tone;
    final mark = tone == null
        ? logo(AppColors.textInversion)
        : PhotoInk(
            urls: tone.urls,
            spot: PhotoSpot.top,
            frameAspect: tone.aspect,
            fallback: AppColors.textInversion,
            builder: (context, ink) => logo(ink),
          );
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: AppSpacing.navBarHeight,
          width: 120,
          child: Center(child: mark),
        ),
      ),
    );
  }
}

class _SlideBody extends StatelessWidget {
  const _SlideBody({
    required this.slide,
    required this.parallax,
    required this.onPrevious,
    required this.onNext,
    required this.onRefresh,
  });

  final MainPageSlide slide;
  final Animation<double> parallax;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final blocks = slide.blocks ?? const <MainPageSlideBlocksItem>[];
    final safe = MediaQuery.paddingOf(context).bottom;
    final nav = safe > 0 ? safe : AppSpacing.tabBarBottom;
    return AppRefresh(
      onRefresh: onRefresh,
      child: ListView(
        physics: appRefreshPhysics,
        padding: EdgeInsets.only(
          bottom: AppSpacing.tabBarHeight + nav + AppSpacing.s16,
        ),
        children: [
          for (var i = 0; i < blocks.length; i++)
            _Block(
              block: blocks[i],
              hero: i == 0,
              parallax: i == 0 ? parallax : _still,
              previous: slide.previous.name,
              next: slide.next.name,
              onPrevious: onPrevious,
              onNext: onNext,
            ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.block,
    required this.hero,
    required this.parallax,
    required this.previous,
    required this.next,
    required this.onPrevious,
    required this.onNext,
  });

  final MainPageSlideBlocksItem block;
  final bool hero;
  final Animation<double> parallax;
  final String previous;
  final String next;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final child = switch (block) {
      final BigMediaBlock block => _BigMedia(
        block: block,
        hero: hero,
        parallax: parallax,
      ),
      final TwoPhotosBlockView block => _TwoPhotos(
        photos: block.photos,
        vertical: block.orientation.toJson() == 'vertical',
        hero: hero,
        parallax: parallax,
      ),
      final TwoPhotosWithPaddingBlockView block => _PaddedPhotos(block: block),
      final FourPhotosBlock block => _FourPhotos(block: block),
      final MediaWithPaddingBlockView block => _PaddedMedia(block: block),
      final ProductCollectionBlockView block => _Collection(block: block),
      final LookCollectionBlockView block => _Looks(block: block),
      final CategoriesBlockView block => _Categories(block: block),
    };
    if (!hero) return child;
    final tone = _blockTone(block);
    HomeHeader header(Color ink) => HomeHeader(
      ink: ink,
      onLocation: () => showCities(context),
      onWomen: () => context.go('/catalog'),
      onMen: () => context.go('/catalog'),
      onLookbooks: () => context.go('/catalog'),
    );
    return _HeroSwipe(
      onPrevious: onPrevious,
      onNext: onNext,
      child: Stack(
        children: [
          child,
          const _HeroScrim(),
          Positioned.fill(
            child: _SlideArrows(
              previous: previous,
              next: next,
              onPrevious: onPrevious,
              onNext: onNext,
              painted: block is! BigMediaBlock,
              tone: tone,
            ),
          ),
          SafeArea(
            bottom: false,
            child: tone == null
                ? header(AppColors.textInversion)
                : PhotoInk(
                    urls: tone.urls,
                    spot: PhotoSpot.top,
                    frameAspect: tone.aspect,
                    fallback: AppColors.textInversion,
                    builder: (context, ink) => header(ink),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Swipe on the first banner only. The rest of the page stays a vertical list.
class _HeroSwipe extends StatefulWidget {
  const _HeroSwipe({
    required this.onPrevious,
    required this.onNext,
    required this.child,
  });

  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Widget child;

  @override
  State<_HeroSwipe> createState() => _HeroSwipeState();
}

class _HeroSwipeState extends State<_HeroSwipe> {
  var _dx = 0.0;

  void _end(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final distance = _dx;
    _dx = 0;
    // A flick decides the direction. A slow drag still counts past [_heroDrag].
    if (velocity.abs() >= _heroFling) {
      if (velocity < 0) {
        widget.onNext();
      } else {
        widget.onPrevious();
      }
      return;
    }
    if (distance <= -_heroDrag) {
      widget.onNext();
    } else if (distance >= _heroDrag) {
      widget.onPrevious();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('home-hero'),
      onHorizontalDragStart: (_) => _dx = 0,
      onHorizontalDragUpdate: (details) => _dx += details.delta.dx,
      onHorizontalDragCancel: () => _dx = 0,
      onHorizontalDragEnd: _end,
      child: widget.child,
    );
  }
}

const _heroFling = 250.0;
const _heroDrag = 48.0;

class _HeroScrim extends StatelessWidget {
  const _HeroScrim();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: AppSpacing.heroScrimHeight,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.heroScrim, AppColors.heroScrimClear],
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideArrows extends StatelessWidget {
  const _SlideArrows({
    required this.previous,
    required this.next,
    required this.onPrevious,
    required this.onNext,
    required this.painted,
    this.tone,
  });

  final String previous;
  final String next;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final _ToneTarget? tone;

  /// Big-media creatives already print the chevrons. Those stay tappable.
  /// Split heroes do not, so the controls are drawn.
  final bool painted;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.sizeOf(context).width / AppSpacing.homeFrame;
    final top = AppSpacing.homeArrowTop * scale - AppSpacing.homeArrowInset;
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: top,
          child: _Arrow(
            key: const ValueKey('home-prev'),
            label: previous,
            left: true,
            painted: painted,
            onTap: onPrevious,
            tone: tone,
          ),
        ),
        Positioned(
          right: 0,
          top: top,
          child: _Arrow(
            key: const ValueKey('home-next'),
            label: next,
            left: false,
            painted: painted,
            onTap: onNext,
            tone: tone,
          ),
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    super.key,
    required this.label,
    required this.left,
    required this.painted,
    required this.onTap,
    this.tone,
  });

  final String label;
  final bool left;
  final bool painted;
  final VoidCallback onTap;
  final _ToneTarget? tone;

  @override
  Widget build(BuildContext context) {
    final tone = this.tone;
    Widget column(Color ink) {
      final mark = SvgPicture.asset(
        'assets/icons/profile_chevron.svg',
        width: AppSpacing.s24,
        height: AppSpacing.s24,
        colorFilter: photoInkFilter(ink),
      );
      return Column(
        children: [
          left ? Transform.flip(flipX: true, child: mark) : mark,
          const SizedBox(height: AppSpacing.s12),
          RotatedBox(
            quarterTurns: 3,
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              style: AppTextStyles.slideLabel.copyWith(color: ink),
            ),
          ),
        ],
      );
    }

    final Widget body;
    if (!painted) {
      body = const SizedBox(width: 44, height: 160);
    } else if (tone == null || tone.urls.isEmpty) {
      body = column(AppColors.textInversion);
    } else {
      body = PhotoInk(
        urls: [left ? tone.urls.first : tone.urls.last],
        spot: _arrowSpot(tone, left: left),
        frameAspect: tone.aspect,
        fallback: AppColors.textInversion,
        builder: (context, ink) => column(ink),
      );
    }
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.homeArrowInset,
          vertical: AppSpacing.homeArrowInset,
        ),
        child: body,
      ),
    );
  }
}

class _ToneTarget {
  const _ToneTarget({
    required this.urls,
    required this.aspect,
    this.vertical = false,
    this.panes = 1,
  });

  final List<String> urls;
  final double aspect;
  final bool vertical;
  final int panes;
}

_ToneTarget? _slideTone(MainPageSlide slide) {
  final block = slide.blocks?.firstOrNull;
  if (block == null) return null;
  return _blockTone(block);
}

_ToneTarget? _blockTone(MainPageSlideBlocksItem block) {
  final hero = AppSpacing.homeFrame / AppSpacing.homeHero;
  return switch (block) {
    BigMediaBlock b => _oneTone(_pairUrl(b.media), hero),
    TwoPhotosBlockView b => _splitTone(b, hero),
    _ => null,
  };
}

/// shortcut: side-by-side photos share one header ink, averaged across both.
_ToneTarget? _splitTone(TwoPhotosBlockView block, double hero) {
  final urls = [for (final photo in block.photos) ?_linkedUrl(photo)];
  if (urls.isEmpty) return null;
  final vertical = block.orientation.toJson() == 'vertical';
  return _ToneTarget(
    urls: vertical ? [urls.first] : urls,
    aspect: vertical ? hero * urls.length : hero / urls.length,
    vertical: vertical,
    panes: urls.length,
  );
}

_ToneTarget? _oneTone(String? url, double aspect) =>
    url == null ? null : _ToneTarget(urls: [url], aspect: aspect);

PhotoSpot _arrowSpot(_ToneTarget tone, {required bool left}) {
  if (tone.vertical && tone.panes == 2) {
    return PhotoSpot(left ? 0 : 0.72, 0.68, 0.28, 0.28);
  }
  return left ? PhotoSpot.midLeft : PhotoSpot.midRight;
}

class _BigMedia extends StatelessWidget {
  const _BigMedia({
    required this.block,
    required this.hero,
    required this.parallax,
  });

  final BigMediaBlock block;
  final bool hero;
  final Animation<double> parallax;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final design = hero ? AppSpacing.homeHero : AppSpacing.homeStory;
    return SizedBox(
      height: width * design / AppSpacing.homeFrame,
      width: double.infinity,
      child: _FramedImage(
        url: _pairUrl(block.media),
        parallax: hero ? parallax : _still,
        onTap: () => _open(context, block.link),
      ),
    );
  }
}

class _TwoPhotos extends StatelessWidget {
  const _TwoPhotos({
    required this.photos,
    required this.vertical,
    required this.hero,
    required this.parallax,
  });

  final List<LinkedMediaPair> photos;
  final bool vertical;
  final bool hero;
  final Animation<double> parallax;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final tiles = [
      for (final photo in photos)
        _FramedImage(
          url: _linkedUrl(photo),
          parallax: hero ? parallax : _still,
          onTap: () => _open(context, photo.link),
        ),
    ];
    if (hero) {
      return SizedBox(
        height: width * AppSpacing.homeHero / AppSpacing.homeFrame,
        width: double.infinity,
        child: vertical
            ? Column(
                children: [for (final tile in tiles) Expanded(child: tile)],
              )
            : Row(children: [for (final tile in tiles) Expanded(child: tile)]),
      );
    }
    if (vertical) {
      final height = width * AppSpacing.homePortrait / AppSpacing.homeFrame;
      return Column(
        children: [
          for (final tile in tiles) SizedBox(height: height, child: tile),
        ],
      );
    }
    return SizedBox(
      height: width * AppSpacing.homeBand / AppSpacing.homeFrame,
      width: double.infinity,
      child: Row(children: [for (final tile in tiles) Expanded(child: tile)]),
    );
  }
}

class _PaddedPhotos extends StatelessWidget {
  const _PaddedPhotos({required this.block});

  final TwoPhotosWithPaddingBlockView block;

  @override
  Widget build(BuildContext context) {
    final pad = _mobilePad(block.padding);
    final vertical = block.orientation.toJson() == 'vertical';
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = math.max(block.photos.length, 1);
        final gaps = vertical ? 0 : pad * (count - 1);
        final tileWidth = vertical
            ? constraints.maxWidth - pad * 2
            : (constraints.maxWidth - pad * 2 - gaps) / count;
        final tileHeight = tileWidth / AppSpacing.homePaddedAspect;
        final tiles = [
          for (final photo in block.photos)
            SizedBox(
              width: tileWidth,
              height: tileHeight,
              child: _FramedImage(
                url: _linkedUrl(photo),
                onTap: () => _open(context, photo.link),
              ),
            ),
        ];
        return Padding(
          padding: EdgeInsets.all(pad),
          child: vertical
              ? Column(children: _gapped(tiles, pad))
              : Row(children: _gapped(tiles, pad)),
        );
      },
    );
  }
}

class _FourPhotos extends StatelessWidget {
  const _FourPhotos({required this.block});

  final FourPhotosBlock block;

  @override
  Widget build(BuildContext context) {
    final photos = block.photos ?? const <MediaPair>[];
    return _Pairs(
      count: photos.length,
      tile: (index) => AspectRatio(
        aspectRatio: 1,
        child: _FramedImage(
          url: _pairUrl(photos[index]),
          onTap: () => _open(context, block.link),
        ),
      ),
    );
  }
}

class _PaddedMedia extends StatelessWidget {
  const _PaddedMedia({required this.block});

  final MediaWithPaddingBlockView block;

  @override
  Widget build(BuildContext context) {
    final pad = _mobilePad(block.padding);
    final width = MediaQuery.sizeOf(context).width;
    return Padding(
      padding: EdgeInsets.all(pad),
      child: SizedBox(
        height: (width - pad * 2) * AppSpacing.homeStory / AppSpacing.homeFrame,
        width: double.infinity,
        child: _FramedImage(
          url: _pairUrl(block.media),
          onTap: () => _open(context, block.link),
        ),
      ),
    );
  }
}

class _Collection extends StatelessWidget {
  const _Collection({required this.block});

  final ProductCollectionBlockView block;

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[];
    for (final group in block.products) {
      final product = group.linkedProducts.firstOrNull;
      if (product == null) continue;
      cards.add(_CollectionCard(product: product));
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s40,
        AppSpacing.s20,
        AppSpacing.s40,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.title.toUpperCase(), style: AppTextStyles.textMSemibold),
          const SizedBox(height: AppSpacing.s16),
          _Pairs(
            count: cards.length,
            gap: AppSpacing.s20,
            tile: (i) => cards[i],
          ),
          if (block.buttonText != null) ...[
            const SizedBox(height: AppSpacing.s16),
            AppButton(
              label: block.buttonText!,
              view: AppButtonView.secondary,
              small: true,
              expand: true,
              onPressed: () => _open(context, block.link),
            ),
          ],
        ],
      ),
    );
  }
}

class _CollectionCard extends ConsumerWidget {
  const _CollectionCard({required this.product});

  final Product2 product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inCart = basketHasAny(ref.watch(cartOfferIdsProvider), [
      product.id,
      for (final size in product.sizes) size.id,
    ]);
    final canAdd = product.sizes.any((size) => size.available);
    final url = productImage(product, smallFirst: true);
    return GestureDetector(
      onTap: product.code == null
          ? null
          : () => context.push('/product/${product.code}'),
      child: ProductCard(
        name: product.name,
        price: product.price == null ? '' : formatRubles(product.price!),
        oldPrice: product.oldPrice == null || product.oldPrice == product.price
            ? null
            : formatRubles(product.oldPrice!),
        badges: [for (final label in product.labels) label.name],
        imageUrl: url,
        heart: WishHeart(
          productId: product.id,
          imageUrl: url,
          frameAspect: ProductCard.photoAspect,
        ),
        image: _FramedImage(url: url),
        action: canAdd || inCart
            ? BasketAddButton(
                inCart: inCart,
                onPressed: () => addProductSizes(
                  context,
                  ref,
                  [
                    for (final size in product.sizes)
                      SizeOption(
                        id: size.id,
                        name: size.name,
                        available: size.available,
                        note: size.availableText,
                      ),
                  ],
                  line: AddedLine(
                    image: flatCardImage(product),
                    color: product.color.name,
                    code: product.code,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _Looks extends StatelessWidget {
  const _Looks({required this.block});

  final LookCollectionBlockView block;

  @override
  Widget build(BuildContext context) {
    final items = block.products ?? const <LookCollectionItemView>[];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s40),
      child: Column(
        children: [
          _Pairs(
            count: items.length,
            tile: (index) {
              final item = items[index];
              final media = item.media.firstOrNull;
              return AspectRatio(
                aspectRatio: AppSpacing.homeLookAspect,
                child: _FramedImage(
                  url: media?.url,
                  onTap: () => _open(context, item.url),
                ),
              );
            },
          ),
          if (block.buttonText != null) ...[
            const SizedBox(height: AppSpacing.s20),
            AppButton(
              label: block.buttonText!,
              view: AppButtonView.secondary,
              small: true,
              expand: true,
              onPressed: () => _open(context, block.link),
            ),
          ],
        ],
      ),
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.block});

  final CategoriesBlockView block;

  @override
  Widget build(BuildContext context) {
    final sections = [
      for (final section in block.sections)
        if (section.hidden != true) section,
    ];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: _Pairs(
        count: sections.length,
        tile: (index) {
          final section = sections[index];
          return GestureDetector(
            onTap: () => _open(context, section.href),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _FramedImage(url: _sectionUrl(section)),
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  section.title.toUpperCase(),
                  style: AppTextStyles.textMSemibold,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Pairs extends StatelessWidget {
  const _Pairs({
    required this.count,
    required this.tile,
    this.gap = AppSpacing.s12,
  });

  final int count;
  final Widget Function(int index) tile;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < count; i += 2) ...[
          if (i > 0) SizedBox(height: gap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tile(i)),
              SizedBox(width: gap),
              Expanded(
                child: i + 1 < count ? tile(i + 1) : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FramedImage extends StatelessWidget {
  const _FramedImage({required this.url, this.onTap, this.parallax = _still});

  final String? url;
  final VoidCallback? onTap;
  final Animation<double> parallax;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: parallax,
          child: AppImage(url, width: double.infinity, height: double.infinity),
          builder: (context, image) => Transform.translate(
            offset: Offset(parallax.value, 0),
            child: image,
          ),
        ),
      ),
    );
  }
}

/// A picture that does not move.
const _still = AlwaysStoppedAnimation<double>(0);

List<Widget> _gapped(List<Widget> children, double gap) {
  return [
    for (var i = 0; i < children.length; i++) ...[
      if (i > 0) SizedBox(width: gap, height: gap),
      children[i],
    ],
  ];
}

double _mobilePad(Object? padding) {
  if (padding is BlockPadding) return padding.mobile.toDouble();
  return AppSpacing.s12;
}

String? _pairUrl(Object? media) {
  if (media is! MediaPair) return null;
  final mobile = media.mobile;
  return mobile is MediaItem ? mobile.url : null;
}

String? _linkedUrl(LinkedMediaPair photo) {
  final mobile = photo.mobile;
  return mobile is MediaItem ? mobile.url : null;
}

String? _sectionUrl(CollectionItem item) {
  final image = item.image;
  if (image is pics.Image) return image.src ?? image.srcX2;
  if (image is pics.CollectionItemImageString && image.value.isNotEmpty) {
    return image.value;
  }
  return null;
}

void _open(BuildContext context, String? link) {
  if (link == null || link.isEmpty) return;
  final product = RegExp(r'/product/([^/]+)/?').firstMatch(link);
  if (product != null) {
    context.push('/product/${product.group(1)}');
    return;
  }
  final path = Uri.tryParse(link)?.path ?? '';
  if (path.startsWith('/catalog')) {
    context.push(
      Uri(
        path: '/catalog/list',
        queryParameters: {'path': catalogSection(path)},
      ).toString(),
    );
    return;
  }
  context.go('/catalog');
}
