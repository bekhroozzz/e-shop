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
                : AppImage(item.image),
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
