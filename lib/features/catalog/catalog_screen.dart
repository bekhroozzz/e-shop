import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/api/api_error.dart';
import '../../core/api/generated/catalog/models/linked_products.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/photo_ink.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../web_pages.dart';
import '../cart/basket.dart';
import '../cart/basket_controller.dart';
import '../cart/basket_mark.dart';
import '../cart/size_sheet.dart';
import '../cart/wish_heart.dart';
import 'catalog_controller.dart';
import 'catalog_query.dart';

/// Photo frame of the catalog grids (165×216), including full-width cards.
const _photoAspect = 165 / 216;

/// Horizontal `one_wide` cards.
const _wideAspect = 16 / 9;

enum _CatalogLayout { mosaic, large, compact }

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({
    super.key,
    this.scope = womenDressesPath,
    this.showBack = false,
    this.showSearch = true,
  });

  final String scope;
  final bool showBack;
  final bool showSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider(scope));
    return catalog.when(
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
          onRetry: () => ref.invalidate(catalogProvider(scope)),
        ),
      ),
      data: (view) => _CatalogBody(
        scope: scope,
        view: view,
        showBack: showBack,
        showSearch: showSearch,
      ),
    );
  }
}

class _CatalogBody extends ConsumerStatefulWidget {
  const _CatalogBody({
    required this.scope,
    required this.view,
    required this.showBack,
    required this.showSearch,
  });

  final String scope;
  final CatalogView view;
  final bool showBack;
  final bool showSearch;

  @override
  ConsumerState<_CatalogBody> createState() => _CatalogBodyState();
}

class _CatalogBodyState extends ConsumerState<_CatalogBody> {
  var _layout = _CatalogLayout.mosaic;

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final blocks = _blocks(view, _layout);
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          if (!widget.showSearch)
            SizedBox(height: MediaQuery.paddingOf(context).top),
          if (widget.showSearch) _SearchEntry(query: view.selection.q),
          _Bar(
            title: view.title,
            showBack: widget.showBack,
            layout: _layout,
            onBack: () => context.pop(),
            onLayout: () => setState(() {
              _layout = switch (_layout) {
                _CatalogLayout.mosaic => _CatalogLayout.large,
                _CatalogLayout.large => _CatalogLayout.compact,
                _CatalogLayout.compact => _CatalogLayout.mosaic,
              };
            }),
            onFilters: () {
              context.push(
                Uri(
                  path: '/filters',
                  queryParameters: {'scope': widget.scope},
                ).toString(),
              );
            },
          ),
          _Tags(scope: widget.scope, view: view),
          Expanded(
            child: ClipRect(
              child: Stack(
                children: [
                  AppRefresh(
                    onRefresh: () => refreshPage(
                      ref,
                      () => ref
                          .read(catalogProvider(widget.scope).notifier)
                          .reload(),
                    ),
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.axis == Axis.vertical &&
                            notification.metrics.extentAfter < 800) {
                          ref
                              .read(catalogProvider(widget.scope).notifier)
                              .loadMore();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        physics: appRefreshPhysics,
                        clipBehavior: Clip.hardEdge,
                        padding: EdgeInsets.only(
                          bottom: AppSpacing.tabBarHeight + bottom,
                        ),
                        itemCount: blocks.length + (view.loadingMore ? 1 : 0),
                        itemBuilder: (context, index) => index < blocks.length
                            ? blocks[index]
                            : const Padding(
                                padding: EdgeInsets.all(AppSpacing.s20),
                                child: Center(child: AppLoader()),
                              ),
                      ),
                    ),
                  ),
                  if (view.refreshing)
                    const Align(
                      alignment: Alignment.topCenter,
                      child: LinearProgressIndicator(
                        minHeight: 2,
                        color: AppColors.controlPrimary,
                        backgroundColor: AppColors.controlTertiary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry({this.query});

  final String? query;

  @override
  Widget build(BuildContext context) {
    final text = query == null || query!.isEmpty ? AppText.searchHint : query!;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s8,
          AppSpacing.s20,
          0,
        ),
        child: InkWell(
          onTap: () => context.push('/catalog/search'),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  text,
                  style: AppTextStyles.textM.copyWith(
                    color: query == null || query!.isEmpty
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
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

class _Bar extends StatelessWidget {
  const _Bar({
    required this.title,
    required this.showBack,
    required this.layout,
    required this.onBack,
    required this.onLayout,
    required this.onFilters,
  });

  final String title;
  final bool showBack;
  final _CatalogLayout layout;
  final VoidCallback onBack;
  final VoidCallback onLayout;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.navBarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                if (showBack)
                  _NavIcon(
                    asset: 'assets/icons/product_back.svg',
                    onTap: onBack,
                    label: 'Назад',
                  )
                else
                  const SizedBox(width: AppSpacing.tabIcon),
                const Spacer(),
                _NavIcon(
                  key: ValueKey('catalog-layout-${layout.name}'),
                  asset: _layoutAsset(layout),
                  onTap: onLayout,
                  label: 'Вид',
                ),
                const SizedBox(width: AppSpacing.s12),
                _NavIcon(
                  asset: 'assets/icons/catalog_filter.svg',
                  onTap: onFilters,
                  label: AppText.filterTitle,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 68),
              child: Text(
                title.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.textM.copyWith(
                  height: 16 / 12,
                  fontVariations: const [FontVariation.weight(500)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _layoutAsset(_CatalogLayout layout) {
  return switch (layout) {
    _CatalogLayout.mosaic => 'assets/icons/catalog_view_mosaic.svg',
    _CatalogLayout.large => 'assets/icons/catalog_view_large.svg',
    _CatalogLayout.compact => 'assets/icons/catalog_view_compact.svg',
  };
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    super.key,
    required this.asset,
    required this.onTap,
    required this.label,
  });

  final String asset;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: IconButton(
        onPressed: onTap,
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 24, height: 44),
        icon: SvgPicture.asset(asset, width: 24, height: 24),
      ),
    );
  }
}

class _Tags extends ConsumerWidget {
  const _Tags({required this.scope, required this.view});

  final String scope;
  final CatalogView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = readTags(view.page.catalogBody);
    if (tags.isEmpty) return const SizedBox.shrink();
    final inPlace = catalogTagsFilterInPlace(tags);
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.s8,
        bottom: AppSpacing.s16,
      ),
      child: SizedBox(
        height: 24,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          itemCount: tags.length,
          separatorBuilder: (context, index) =>
              const SizedBox(width: AppSpacing.s20),
          itemBuilder: (context, index) {
            final tag = tags[index];
            return InkWell(
              onTap: view.refreshing
                  ? null
                  : () {
                      if (inPlace) {
                        ref
                            .read(catalogProvider(scope).notifier)
                            .openSection(tag.url);
                        return;
                      }
                      final section = catalogSection(tag.url);
                      if (section == catalogSection(view.selection.path)) {
                        return;
                      }
                      context.push(
                        Uri(
                          path: '/catalog/list',
                          queryParameters: {'path': section},
                        ).toString(),
                      );
                    },
              child: Center(
                child: Text(
                  tag.title.toUpperCase(),
                  style: tag.selected
                      ? AppTextStyles.textS.copyWith(
                          fontVariations: const [FontVariation.weight(600)],
                        )
                      : AppTextStyles.textS,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

List<Widget> _blocks(CatalogView view, _CatalogLayout layout) {
  final products = view.products;
  if (products.isEmpty) return const [SizedBox(height: AppSpacing.s40)];
  if (layout == _CatalogLayout.large) {
    return [
      for (final product in products)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            0,
            AppSpacing.s20,
            AppSpacing.s8,
          ),
          child: _Card(product: product),
        ),
    ];
  }
  if (layout == _CatalogLayout.compact) return _compactRows(products);
  final templates = view.page.catalogBody.templates;
  final pattern = templates == null || templates.isEmpty
      ? const [(view: 'eight', amount: 4)]
      : [
          for (final item in templates)
            (view: item.view, amount: item.productsAmount),
        ];
  final blocks = <Widget>[];
  var index = 0;
  var step = 0;
  while (index < products.length) {
    final template = pattern[step % pattern.length];
    step += 1;
    final end = (index + template.amount).clamp(0, products.length);
    final chunk = products.sublist(index, end);
    index = end;
    final view = template.view;
    if ((view == 'five_left' || view == 'five_right') && chunk.length == 5) {
      final left = view == 'five_left';
      blocks.add(
        Column(
          children: [
            if (left) _hero(chunk.first),
            _pairs(left ? chunk.sublist(1) : chunk.sublist(0, 4)),
            if (!left) _hero(chunk.last),
          ],
        ),
      );
    } else if (view == 'one_long' || view == 'one_wide') {
      blocks.add(
        Column(
          children: [
            for (final product in chunk)
              _hero(product, wide: view == 'one_wide'),
          ],
        ),
      );
    } else {
      blocks.add(_pairs(chunk));
    }
  }
  return blocks;
}

Widget _hero(LinkedProducts product, {bool wide = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
    child: _Card(product: product, wide: wide),
  );
}

List<Widget> _compactRows(List<LinkedProducts> products) {
  final rows = <Widget>[];
  for (var i = 0; i < products.length; i += 3) {
    Widget cell(int index) {
      if (index >= products.length) return const SizedBox.shrink();
      return _Card(product: products[index], compact: true);
    }

    rows.add(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: cell(i)),
            const SizedBox(width: AppSpacing.s8),
            Expanded(child: cell(i + 1)),
            const SizedBox(width: AppSpacing.s8),
            Expanded(child: cell(i + 2)),
          ],
        ),
      ),
    );
  }
  return rows;
}

Widget _pairs(List<LinkedProducts> products) {
  final rows = <Widget>[];
  for (var i = 0; i < products.length; i += 2) {
    rows.add(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _Card(product: products[i])),
            const SizedBox(width: AppSpacing.s20),
            Expanded(
              child: i + 1 < products.length
                  ? _Card(product: products[i + 1])
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
  return Column(children: rows);
}

class _Card extends ConsumerStatefulWidget {
  const _Card({required this.product, this.compact = false, this.wide = false});

  final LinkedProducts product;
  final bool compact;

  /// Full-width `one_wide`: 16/9 with horizontal media, else [_photoAspect].
  final bool wide;

  @override
  ConsumerState<_Card> createState() => _CardState();
}

class _CardState extends ConsumerState<_Card> {
  var _page = 0;

  @override
  void didUpdateWidget(_Card oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_colorId(oldWidget.product) != _colorId(widget.product)) _page = 0;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final item = product.linkedProducts.firstOrNull;
    if (item == null) return const SizedBox.shrink();
    final canAdd = item.sizes.any((size) => size.available);
    final inCart = basketHasAny(ref.watch(cartOfferIdsProvider), [
      item.id,
      for (final size in item.sizes) size.id,
    ]);
    final media = catalogCardMedia(
      item,
      compact: widget.compact,
      wide: widget.wide,
    );
    final aspect = media.horizontal ? _wideAspect : _photoAspect;
    final urls = media.urls;
    final page = urls.isEmpty ? 0 : _page.clamp(0, urls.length - 1);
    // shortcut: a playing video is not sampled; the still under that page is.
    if (!widget.compact) warmPhotoTones(urls, frameAspect: aspect);
    final photo = _CardMedia(
      key: ValueKey(item.id),
      media: media,
      onPage: widget.compact
          ? null
          : (value) {
              if (value != _page) setState(() => _page = value);
            },
    );
    return GestureDetector(
      onTap: item.code == null
          ? null
          : () => context.push('/product/${item.code}'),
      child: widget.compact
          ? _CompactPhoto(
              photo: photo,
              canAdd: canAdd,
              inCart: inCart,
              onAdd: () => _pickSize(context, ref),
            )
          : _DetailedCard(
              name: item.name,
              price: item.price == null ? '' : formatRubles(item.price!),
              oldPrice: item.oldPrice == null || item.oldPrice == item.price
                  ? null
                  : formatRubles(item.oldPrice!),
              badges: [for (final label in item.labels) label.name],
              caption: product.moreColors > 0
                  ? counted(product.moreColors, 'цвет', 'цвета', 'цветов')
                  : null,
              photo: photo,
              aspect: aspect,
              toneUrl: urls.isEmpty ? null : urls[page],
              favoriteId: item.id,
              canAdd: canAdd,
              inCart: inCart,
              onAdd: () => _pickSize(context, ref),
            ),
    );
  }

  Future<void> _pickSize(BuildContext context, WidgetRef ref) async {
    final item = widget.product.linkedProducts.firstOrNull;
    if (item == null) return;
    await addProductSizes(
      context,
      ref,
      [
        for (final size in item.sizes)
          SizeOption(
            id: size.id,
            name: size.name,
            available: size.available,
            note: size.availableText,
          ),
      ],
      line: AddedLine(
        image: flatCardImage(item),
        color: item.color.name,
        code: item.code,
      ),
    );
  }
}

class _DetailedCard extends StatelessWidget {
  const _DetailedCard({
    required this.name,
    required this.price,
    required this.badges,
    required this.photo,
    required this.aspect,
    required this.toneUrl,
    required this.favoriteId,
    required this.canAdd,
    required this.inCart,
    required this.onAdd,
    this.oldPrice,
    this.caption,
  });

  final String name;
  final String price;
  final String? oldPrice;
  final List<String> badges;
  final String? caption;
  final Widget photo;
  final double aspect;
  final String? toneUrl;
  final int favoriteId;
  final bool canAdd;
  final bool inCart;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: aspect,
            child: ColoredBox(
              color: AppColors.backgroundSecondary,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  photo,
                  if (badges.isNotEmpty)
                    Positioned(
                      left: AppSpacing.s12,
                      top: AppSpacing.s12,
                      child: PhotoLabels(
                        labels: badges,
                        url: toneUrl,
                        frameAspect: aspect,
                      ),
                    ),
                  Positioned(
                    top: AppSpacing.s8,
                    right: AppSpacing.s8,
                    child: WishHeart(
                      productId: favoriteId,
                      imageUrl: toneUrl,
                      frameAspect: aspect,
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
                      name.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardNameXs,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Row(
                      children: [
                        Text(price, style: AppTextStyles.cardNameXs),
                        if (oldPrice != null) ...[
                          const SizedBox(width: AppSpacing.s4),
                          Text(
                            oldPrice!,
                            style: AppTextStyles.cardNameXs.copyWith(
                              color: AppColors.textPrimaryDisabled,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (caption != null) ...[
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        caption!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardNameXs.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (canAdd || inCart)
                BasketAddButton(inCart: inCart, onPressed: onAdd),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactPhoto extends StatelessWidget {
  const _CompactPhoto({
    required this.photo,
    required this.canAdd,
    required this.inCart,
    required this.onAdd,
  });

  final Widget photo;
  final bool canAdd;
  final bool inCart;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: AspectRatio(
        aspectRatio: _photoAspect,
        child: ColoredBox(
          color: AppColors.backgroundSecondary,
          child: Stack(
            fit: StackFit.expand,
            children: [
              photo,
              if (canAdd || inCart)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: BasketAddButton(
                    inCart: inCart,
                    onPressed: onAdd,
                    contrast: true,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

int? _colorId(LinkedProducts product) =>
    product.linkedProducts.firstOrNull?.id;

/// Card picture: muted looping video, or the photo slider (also the fallback
/// while the video loads or if it fails).
class _CardMedia extends StatefulWidget {
  const _CardMedia({super.key, required this.media, this.onPage});

  final CatalogCardMedia media;
  final ValueChanged<int>? onPage;

  @override
  State<_CardMedia> createState() => _CardMediaState();
}

class _CardMediaState extends State<_CardMedia> {
  VideoPlayerController? _video;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    final url = widget.media.video;
    if (url == null) return;
    final video = VideoPlayerController.networkUrl(Uri.parse(url));
    _video = video;
    video
        .initialize()
        .then((_) async {
          if (!mounted) return;
          await video.setVolume(0);
          await video.setLooping(true);
          await video.play();
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.media.urls;
    final video = _video;
    final slider = urls.length < 2
        ? AppImage(
            urls.firstOrNull,
            width: double.infinity,
            height: double.infinity,
          )
        : PageView.builder(
            itemCount: urls.length,
            onPageChanged: widget.onPage,
            itemBuilder: (context, index) => AppImage(
              urls[index],
              width: double.infinity,
              height: double.infinity,
            ),
          );
    if (video == null || _failed) return slider;
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: video,
      builder: (context, value, _) => !value.isInitialized || value.hasError
          ? slider
          : SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox.fromSize(
                  size: value.size,
                  child: VideoPlayer(video),
                ),
              ),
            ),
    );
  }
}
