part of 'cart_screen.dart';

class _Wishlist extends ConsumerWidget {
  const _Wishlist({required this.bottom});

  final double bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(wishlistProvider);
    final saved = ref.watch(favoriteIdsProvider).value;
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
        onRetry: () {
          ref.invalidate(favoriteIdsProvider);
          ref.invalidate(wishlistProvider);
        },
      ),
      data: (loaded) {
        final items = saved == null
            ? loaded
            : [
                for (final item in loaded)
                  if (saved.contains(item.id)) item,
              ];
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

class _WishCard extends ConsumerStatefulWidget {
  const _WishCard({required this.item});

  final WishItem item;

  @override
  ConsumerState<_WishCard> createState() => _WishCardState();
}

class _WishCardState extends ConsumerState<_WishCard> {
  var _page = 0;

  @override
  void didUpdateWidget(_WishCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) _page = 0;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final inCart = basketHasAny(ref.watch(cartOfferIdsProvider), [
      item.id,
      for (final size in item.sizes) size.id,
    ]);
    final canAdd =
        item.sizes.isEmpty || item.sizes.any((size) => size.available);
    final urls = item.photos.isNotEmpty ? item.photos : <String>[?item.image];
    final page = urls.isEmpty ? 0 : _page.clamp(0, urls.length - 1);
    final tone = urls.isEmpty ? null : urls[page];
    if (urls.isNotEmpty) {
      warmPhotoTones(urls, frameAspect: ProductCard.photoAspect);
    }
    return GestureDetector(
      onTap: item.code == null
          ? null
          : () => context.push('/product/${item.code}'),
      child: ProductCard(
        name: item.name,
        price: item.price == null ? '' : formatRubles(item.price!),
        oldPrice: item.oldPrice == null || item.oldPrice == item.price
            ? null
            : formatRubles(item.oldPrice!),
        badges: item.badges,
        imageUrl: tone,
        heart: WishHeart(
          productId: item.id,
          imageUrl: tone,
          frameAspect: ProductCard.photoAspect,
        ),
        image: CardMedia(
          key: ValueKey(item.id),
          media: CatalogCardMedia(urls: urls, video: item.video),
          onPage: (value) {
            if (value != _page) setState(() => _page = value);
          },
        ),
        action: canAdd || inCart
            ? BasketAddButton(
                key: Key('wish-add-${item.id}'),
                inCart: inCart,
                onPressed: () => _add(context, ref),
              )
            : null,
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final item = widget.item;
    final line = AddedLine(
      image: item.flatImage ?? item.image,
      color: item.color,
      code: item.code,
    );
    if (item.sizes.isEmpty) {
      final pending = startMayLike(ref, item.code);
      await ref.read(smallBasketProvider.notifier).add(item.id);
      if (!context.mounted) return;
      if (ref.read(smallBasketProvider).value?.notice != null) return;
      await showAddedSheet(context, line, pending: pending);
      return;
    }
    await addProductSizes(context, ref, [
      for (final size in item.sizes)
        SizeOption(
          id: size.id,
          name: size.name,
          available: size.available,
          note: size.note,
        ),
    ], line: line);
  }
}
