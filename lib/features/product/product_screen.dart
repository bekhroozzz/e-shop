import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/product_card.dart';
import '../../web_pages.dart';
import '../cart/basket.dart';
import '../cart/basket_controller.dart';
import '../cart/wishlist_controller.dart';
import '../cart/size_sheet.dart';
import 'product_controller.dart';
import 'product_page.dart';

class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productProvider(code));
    return product.when(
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
          onRetry: () => ref.invalidate(productProvider(code)),
        ),
      ),
      data: (page) => _ProductBody(page: page),
    );
  }
}

class _ProductBody extends ConsumerStatefulWidget {
  const _ProductBody({required this.page});

  final ProductPage page;

  @override
  ConsumerState<_ProductBody> createState() => _ProductBodyState();
}

class _ProductBodyState extends ConsumerState<_ProductBody> {
  final _rails = <String, GlobalKey>{};
  final _sizesKey = GlobalKey();
  final _open = <String>{};
  String? _notice;

  @override
  Widget build(BuildContext context) {
    final details = widget.page.details;
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                _Gallery(
                  images: details.images,
                  lookTitle: _lookTitle(),
                  onLook: _scrollToLook,
                  onBack: () => context.pop(),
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
                _Accordion(
                  key: _sizesKey,
                  details: details,
                  open: _open,
                  onToggle: (title) {
                    setState(() {
                      if (!_open.add(title)) _open.remove(title);
                    });
                  },
                ),
                for (final rail in widget.page.rails) ...[
                  const SizedBox(height: AppSpacing.s40),
                  _Rail(
                    key: _rails.putIfAbsent(rail.title, GlobalKey.new),
                    rail: rail,
                  ),
                ],
                const SizedBox(height: AppSpacing.s24),
              ],
            ),
          ),
          _ActionBar(
            details: details,
            notice: _notice,
            inCart: _inCart(details, ref.watch(basketProvider).value),
            favorite: _saved(details, ref.watch(favoriteIdsProvider).value),
            onAdd: details.canBuy ? _add : null,
            onCart: () => context.go('/cart'),
            onFavorite: _favorite,
          ),
        ],
      ),
    );
  }

  bool _inCart(ProductDetails details, BasketView? basket) {
    if (basket == null) return false;
    final ids = <int>{
      for (final size in details.sizes)
        if (size.id != null) size.id!,
      for (final color in details.colors)
        if (color.productId != null) color.productId!,
    };
    return basket.lines.any((line) => ids.contains(line.productId));
  }

  bool _saved(ProductDetails details, List<int>? ids) {
    if (ids == null) return false;
    final color = details.colors
        .where((item) => item.selected && item.productId != null)
        .firstOrNull;
    final id = color?.productId;
    return id != null && ids.contains(id);
  }

  String? _lookTitle() {
    for (final rail in widget.page.rails) {
      if (rail.title == AppText.wholeLook) return rail.title;
    }
    return null;
  }

  Future<void> _add() async {
    final details = widget.page.details;
    if (details.sizes.isEmpty) {
      final color = details.colors
          .where((item) => item.selected && item.productId != null)
          .firstOrNull;
      final id = color?.productId ?? details.colors.firstOrNull?.productId;
      if (id != null) await _send(id);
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
    await _send(id);
  }

  void _openSizes() {
    Navigator.pop(context);
    setState(() => _open.add(AppText.productSizes));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _sizesKey.currentContext;
      if (target != null) Scrollable.ensureVisible(target);
    });
  }

  Future<void> _send(int id) async {
    await ref.read(basketProvider.notifier).add(id);
    if (!mounted) return;
    setState(() => _notice = ref.read(basketProvider).value?.notice);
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

  void _scrollToLook() {
    final key = _rails[AppText.wholeLook];
    final target = key?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target);
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.images,
    required this.lookTitle,
    required this.onLook,
    required this.onBack,
  });

  final List<String> images;
  final String? lookTitle;
  final VoidCallback onLook;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final images = this.images;
    return AspectRatio(
      aspectRatio: 402 / 684,
      child: ColoredBox(
        color: AppColors.backgroundSecondary,
        child: Stack(
          children: [
            if (images.isEmpty)
              const SizedBox.expand()
            else
              PageView(
                children: [
                  for (final url in images)
                    Image.network(
                      url,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) =>
                          const ColoredBox(
                            color: AppColors.backgroundSecondary,
                          ),
                    ),
                ],
              ),
            Positioned(
              top: MediaQuery.paddingOf(context).top,
              left: AppSpacing.s8,
              child: _IconHit(
                onPressed: onBack,
                child: SvgPicture.asset(
                  'assets/icons/product_back.svg',
                  width: 24,
                  height: 24,
                ),
              ),
            ),
            if (lookTitle != null)
              Positioned(
                right: AppSpacing.s20,
                bottom: AppSpacing.s16,
                child: TextButton(
                  onPressed: onLook,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    foregroundColor: AppColors.textInversion,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4,
                    ),
                  ),
                  child: Text(
                    lookTitle!.toUpperCase(),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textInversion,
                      fontVariations: const [FontVariation.weight(500)],
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.textInversion,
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

class _Description extends StatelessWidget {
  const _Description({required this.details});

  final ProductDetails details;

  @override
  Widget build(BuildContext context) {
    final article = details.article;
    return Text.rich(
      TextSpan(
        style: AppTextStyles.textS,
        children: [
          TextSpan(text: details.description),
          if (article.isNotEmpty) ...[
            const TextSpan(text: '\n'),
            TextSpan(text: '${AppText.article} $article'),
          ],
        ],
      ),
    );
  }
}

class _Accordion extends StatelessWidget {
  const _Accordion({
    super.key,
    required this.details,
    required this.open,
    required this.onToggle,
  });

  final ProductDetails details;
  final Set<String> open;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, Widget?)>[
      (
        AppText.payAndDelivery,
        details.deliveries.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final delivery in details.deliveries)
                    Text(
                      delivery.price == null
                          ? delivery.name
                          : '${delivery.name}  ${formatRubles(delivery.price!)}',
                      style: AppTextStyles.textS,
                    ),
                ],
              ),
      ),
      (
        AppText.productSizes,
        details.sizes.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final size in details.sizes)
                    Text(
                      size.note.isEmpty
                          ? size.name
                          : '${size.name}  ${size.note}',
                      style: AppTextStyles.textS.copyWith(
                        color: size.available
                            ? AppColors.textPrimary
                            : AppColors.textPrimaryDisabled,
                      ),
                    ),
                ],
              ),
      ),
      (
        AppText.composition,
        details.consist.isEmpty && details.care.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (details.consist.isNotEmpty)
                    Text(details.consist, style: AppTextStyles.textS),
                  if (details.care.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.s32,
                        top: AppSpacing.s8,
                      ),
                      child: Text(details.care, style: AppTextStyles.textS),
                    ),
                ],
              ),
      ),
      (AppText.reviews, null),
      if (details.shops.isNotEmpty)
        (
          'Наличие в ${counted(details.shops.length, 'магазине', 'магазинах', 'магазинах')}',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final shop in details.shops)
                Text(shop, style: AppTextStyles.textS),
            ],
          ),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s40),
      child: Column(
        children: [
          for (final row in rows)
            _Row(
              title: row.$1,
              rating: row.$1 == AppText.reviews ? details.rating : null,
              open: open.contains(row.$1),
              body: row.$2,
              onPressed: row.$2 == null ? null : () => onToggle(row.$1),
            ),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.controlBorder,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.open,
    required this.body,
    required this.onPressed,
    this.rating,
  });

  final String title;
  final int? rating;
  final bool open;
  final Widget? body;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(double.infinity, 44),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: AppColors.textPrimary,
            disabledForegroundColor: AppColors.textPrimary,
            alignment: Alignment.centerLeft,
          ),
          child: Row(
            children: [
              Text(title.toUpperCase(), style: AppTextStyles.textS),
              if (rating != null) ...[
                const SizedBox(width: AppSpacing.s8),
                SvgPicture.asset(
                  'assets/icons/product_star.svg',
                  width: 12,
                  height: 12,
                ),
                const SizedBox(width: AppSpacing.s4),
                Text(
                  '$rating',
                  style: AppTextStyles.textS.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const Spacer(),
              open
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: Center(
                        child: SizedBox(
                          width: 10,
                          height: 1,
                          child: ColoredBox(color: AppColors.textPrimary),
                        ),
                      ),
                    )
                  : SvgPicture.asset(
                      'assets/icons/product_plus.svg',
                      width: 16,
                      height: 16,
                    ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: open && body != null
              ? Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: body,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({super.key, required this.rail});

  final ProductRail rail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Text(rail.title, style: AppTextStyles.h2),
        ),
        const SizedBox(height: AppSpacing.s16),
        SizedBox(
          height: 360,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            itemCount: rail.items.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.s20),
            itemBuilder: (context, index) {
              final item = rail.items[index];
              return SizedBox(
                width: AppSpacing.productCardWidth,
                child: GestureDetector(
                  onTap: item.code == null
                      ? null
                      : () => context.push('/product/${item.code}'),
                  child: ProductCard(
                    name: item.name,
                    price: item.price == null ? '' : formatRubles(item.price!),
                    oldPrice:
                        item.oldPrice == null || item.oldPrice == item.price
                        ? null
                        : formatRubles(item.oldPrice!),
                    badges: item.badges,
                    image: item.image == null
                        ? null
                        : Image.network(
                            item.image!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const ColoredBox(
                                  color: AppColors.backgroundSecondary,
                                ),
                          ),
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
    final bottom = MediaQuery.paddingOf(context).bottom;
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
          AppSpacing.s40 + bottom,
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
                      if (details.labels.isNotEmpty)
                        Text(
                          details.labels.first.toUpperCase(),
                          style: AppTextStyles.caption,
                        ),
                      Text(
                        details.name.toUpperCase(),
                        style: AppTextStyles.textS,
                      ),
                      if (price != null)
                        Row(
                          children: [
                            Text(
                              formatRubles(price),
                              style: AppTextStyles.buttonS,
                            ),
                            if (showOld) ...[
                              const SizedBox(width: AppSpacing.s8),
                              Text(
                                formatRubles(old),
                                style: AppTextStyles.textS.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              if (details.discount != null) ...[
                                const SizedBox(width: AppSpacing.s4),
                                Text(
                                  '-${details.discount}%',
                                  style: AppTextStyles.textS,
                                ),
                              ],
                            ],
                          ],
                        ),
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
                            _Swatch(color: color),
                        ],
                      ),
                      if (colorName.isNotEmpty)
                        Text(
                          colorName.toUpperCase(),
                          style: AppTextStyles.caption,
                        ),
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
                    label: inCart ? AppText.goCart : AppText.addToCart,
                    onPressed: !details.canBuy
                        ? null
                        : inCart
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
  const _Swatch({required this.color});

  final ProductColor color;

  @override
  Widget build(BuildContext context) {
    final hex = _hex(color.hex);
    return Padding(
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

Color? _hex(String? value) {
  if (value == null) return null;
  final raw = value.replaceFirst('#', '');
  if (raw.length != 6) return null;
  final parsed = int.tryParse(raw, radix: 16);
  if (parsed == null) return null;
  return Color(0xFF000000 | parsed);
}
