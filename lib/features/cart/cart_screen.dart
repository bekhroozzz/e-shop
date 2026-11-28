import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/product_card.dart';
import '../../web_pages.dart';
import '../../core/api/generated/catalog/models/linked_products.dart';
import '../catalog/catalog_controller.dart';
import '../catalog/catalog_query.dart';
import 'basket.dart';
import 'basket_controller.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key, this.wishlist = false});

  final bool wishlist;

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  late var _wishlist = widget.wishlist;
  var _promoOpen = false;
  final _promo = TextEditingController();

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom =
        AppSpacing.tabBarHeight +
        AppSpacing.tabBarBottom +
        MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          const _Logo(),
          _Tabs(
            wishlist: _wishlist,
            onCart: () => setState(() => _wishlist = false),
            onWishlist: () => setState(() => _wishlist = true),
          ),
          Expanded(
            child: _wishlist
                ? _Wishlist(bottom: bottom)
                : _Basket(
                    bottom: bottom,
                    promo: _promo,
                    promoOpen: _promoOpen,
                    onPromo: () {
                      setState(() => _promoOpen = true);
                    },
                    onApply: () {
                      ref
                          .read(basketProvider.notifier)
                          .applyPromo(_promo.text.trim());
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Basket extends ConsumerWidget {
  const _Basket({
    required this.bottom,
    required this.promo,
    required this.promoOpen,
    required this.onPromo,
    required this.onApply,
  });

  final double bottom;
  final TextEditingController promo;
  final bool promoOpen;
  final VoidCallback onPromo;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basket = ref.watch(basketProvider);
    return basket.when(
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
        return ListView(
          padding: EdgeInsets.only(bottom: bottom),
          children: [
            if (view.notice != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s20),
                child: Text(view.notice!, style: AppTextStyles.textS),
              ),
            for (final line in view.available) _Line(line: line),
            if (view.unavailable.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s16,
                  AppSpacing.s20,
                  AppSpacing.s8,
                ),
                child: Text(
                  AppText.unavailable.toUpperCase(),
                  style: AppTextStyles.textS,
                ),
              ),
              for (final line in view.unavailable) _Line(line: line),
            ],
            _Summary(
              view: view,
              promo: promo,
              promoOpen: promoOpen,
              onPromo: onPromo,
              onApply: onApply,
            ),
          ],
        );
      },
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        0,
        AppSpacing.s20,
        AppSpacing.s16,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            height: 140,
            child: line.picture.isEmpty
                ? const ColoredBox(color: AppColors.backgroundSecondary)
                : Image.network(
                    line.picture,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(color: AppColors.backgroundSecondary),
                  ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name.toUpperCase(),
                  style: AppTextStyles.caption.copyWith(
                    fontVariations: const [FontVariation.weight(500)],
                    color: AppColors.textPrimary,
                  ),
                ),
                if (line.article.isNotEmpty)
                  Text(
                    '${AppText.article} ${line.article}'.toUpperCase(),
                    style: AppTextStyles.caption,
                  ),
                if (options.isNotEmpty)
                  Text(options.toUpperCase(), style: AppTextStyles.caption),
                const SizedBox(height: AppSpacing.s8),
                _Counter(line: line),
                const SizedBox(height: AppSpacing.s8),
                Text(formatRubles(line.price), style: AppTextStyles.buttonS),
                if (line.basePrice > line.price)
                  Text(
                    formatRubles(line.basePrice),
                    style: AppTextStyles.caption.copyWith(
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
          ),
          _Hit(
            onPressed: () =>
                ref.read(basketProvider.notifier).favorite(line.productId),
            child: SvgPicture.asset(
              'assets/icons/product_heart.svg',
              width: 16,
              height: 16,
            ),
          ),
        ],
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
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.controlBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Hit(
            onPressed: line.quantity > 1
                ? () => notifier.setQuantity(line.basketId, line.quantity - 1)
                : () => notifier.remove(line.basketId),
            child: const Text('–', style: AppTextStyles.textM),
          ),
          SizedBox(
            width: 24,
            child: Text(
              '${line.quantity}',
              style: AppTextStyles.textM,
              textAlign: TextAlign.center,
            ),
          ),
          _Hit(
            onPressed: limit != null && line.quantity >= limit
                ? null
                : () => notifier.setQuantity(line.basketId, line.quantity + 1),
            child: const Text('+', style: AppTextStyles.textM),
          ),
        ],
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
    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppText.yourOrder.toUpperCase(),
              style: AppTextStyles.textMSemibold,
            ),
            const SizedBox(height: AppSpacing.s16),
            if (promoOpen)
              Row(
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
                  _Hit(
                    onPressed: onApply,
                    child: const Text('OK', style: AppTextStyles.textS),
                  ),
                ],
              )
            else
              TextButton(
                onPressed: onPromo,
                child: Text(
                  AppText.enterPromo.toUpperCase(),
                  style: AppTextStyles.buttonM,
                ),
              ),
            if (view.promoError != null)
              Text(view.promoError!, style: AppTextStyles.textS),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                Text(
                  AppText.total.toUpperCase(),
                  style: AppTextStyles.textMSemibold,
                ),
                const Spacer(),
                Text(
                  view.sum == null ? '' : formatRubles(view.sum!),
                  style: AppTextStyles.textMSemibold,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            AppButton(
              label: AppText.goCheckout,
              onPressed: () => context.push('/checkout'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Wishlist extends ConsumerWidget {
  const _Wishlist({required this.bottom});

  final double bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(wishlistProvider);
    return list.when(
      loading: () => const Center(child: AppLoader()),
      error: (error, _) => AppErrorState(
        message: error is ApiException ? error.message : AppText.requestFailed,
        onRetry: () => ref.invalidate(wishlistProvider),
      ),
      data: (items) {
        if (items.isEmpty) {
          return _Empty(
            bottom: bottom,
            icon: 'assets/icons/tab_favorites.svg',
            message: AppText.wishlistEmpty,
          );
        }
        return ListView(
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
        );
      },
    );
  }
}

class _WishCard extends StatelessWidget {
  const _WishCard({required this.item});

  final WishItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.code == null
          ? null
          : () => context.push('/product/${item.code}'),
      child: ProductCard(
        name: item.name,
        price: item.price == null ? '' : formatRubles(item.price!),
        image: item.image == null
            ? null
            : Image.network(item.image!, fit: BoxFit.cover),
      ),
    );
  }
}

class WishItem {
  const WishItem({this.code, required this.name, this.price, this.image});

  final String? code;
  final String name;
  final int? price;
  final String? image;
}

final wishlistProvider = FutureProvider<List<WishItem>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get<Object>(
      '/api/catalog/favorite-products/full',
      queryParameters: const {'size': 24, 'page': 1},
    );
    return readWishlist(response.data);
  } on DioException catch (error) {
    final parsed = error.error;
    if (parsed is ApiException) throw parsed;
    throw ApiException(AppText.requestFailed);
  }
});

List<WishItem> readWishlist(Object? data) {
  if (data is! Map) return const [];
  final items = data['items'] ?? data['elements'];
  return [
    for (final card in readLinkedList(items))
      if (card.linkedProducts.isNotEmpty)
        WishItem(
          code: card.linkedProducts.first.code,
          name: card.linkedProducts.first.name,
          price: card.linkedProducts.first.price,
          image: productImage(card.linkedProducts.first),
        ),
  ];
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
    final popular = ref.watch(popularProvider);
    return ListView(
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
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s20),
          child: AppButton(
            label: AppText.goCatalog,
            view: AppButtonView.border,
            onPressed: () => context.go('/catalog'),
          ),
        ),
        popular.maybeWhen(
          data: (products) => products.isEmpty
              ? const SizedBox.shrink()
              : _Novelties(products: products),
          orElse: () => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _Novelties extends StatelessWidget {
  const _Novelties({required this.products});

  final List<LinkedProducts> products;

  @override
  Widget build(BuildContext context) {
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
        const SizedBox(height: AppSpacing.s16),
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            itemCount: products.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.s20),
            itemBuilder: (context, index) {
              final card = products[index];
              final item = card.linkedProducts.firstOrNull;
              if (item == null) return const SizedBox.shrink();
              return SizedBox(
                width: 160,
                child: ProductCard(
                  name: item.name,
                  price: item.price == null ? '' : formatRubles(item.price!),
                  oldPrice: item.oldPrice == null || item.oldPrice == item.price
                      ? null
                      : formatRubles(item.oldPrice!),
                  image: Image.network(
                    productImage(item) ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(color: AppColors.backgroundSecondary),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.navBarHeight,
      child: Center(
        child: SvgPicture.asset(
          'assets/icons/logo.svg',
          colorFilter: const ColorFilter.mode(
            AppColors.textPrimary,
            BlendMode.srcIn,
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
        _Tab(label: AppText.cart, selected: !wishlist, onPressed: onCart),
        _Tab(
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
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 44),
            foregroundColor: AppColors.textPrimary,
            shape: const RoundedRectangleBorder(),
          ),
          child: Text(label.toUpperCase(), style: AppTextStyles.textS),
        ),
      ),
    );
  }
}

class _Hit extends StatelessWidget {
  const _Hit({required this.onPressed, required this.child});

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: child,
      ),
    );
  }
}
