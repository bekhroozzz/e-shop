import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_loader.dart';
import '../../web_pages.dart';
import '../product/product_controller.dart';
import '../product/product_page.dart';
import 'basket.dart';
import 'basket_controller.dart';
import 'size_sheet.dart';
import 'wish_heart.dart';

/// What was just added, plus where its recommendation row comes from.
class AddedLine {
  const AddedLine({
    this.image,
    this.color = '',
    this.size = '',
    this.code,
    this.rail,
  });

  final String? image;
  final String color;
  final String size;

  /// Product code for `linked/may_like/` when the row is not already known.
  final String? code;

  /// Row to show. Null with no pending request means the header only.
  final ProductRail? rail;

  AddedLine copyWith({String? size, ProductRail? rail}) {
    return AddedLine(
      image: image,
      color: color,
      size: size ?? this.size,
      code: code,
      rail: rail ?? this.rail,
    );
  }
}

/// Fixed at 80% of the screen. The header stays; the products scroll.
Future<void> showAddedSheet(
  BuildContext context,
  AddedLine line, {
  Future<ProductRail?>? pending,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundBase,
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    builder: (context) => AddedSheet(line: line, pending: pending),
  );
}

/// `GET /linked/may_like/` in parallel with the add. A miss is an empty row.
Future<ProductRail?> startMayLike(WidgetRef ref, String? code) {
  if (code == null || code.isEmpty) return Future.value(null);
  try {
    return loadMayLike(ref.read(dioProvider), code);
  } catch (_) {
    return Future.value(null);
  }
}

class AddedSheet extends ConsumerStatefulWidget {
  const AddedSheet({super.key, required this.line, this.pending});

  final AddedLine line;
  final Future<ProductRail?>? pending;

  @override
  ConsumerState<AddedSheet> createState() => _AddedSheetState();
}

class _AddedSheetState extends ConsumerState<AddedSheet> {
  late AddedLine _line;
  ProductRail? _rail;
  var _loading = false;
  Object? _ticket;

  @override
  void initState() {
    super.initState();
    _line = widget.line;
    final pending = widget.pending;
    if (pending == null) {
      _rail = widget.line.rail;
    } else {
      _take(pending);
    }
  }

  void _take(Future<ProductRail?> pending, {bool notify = false}) {
    final ticket = Object();
    _ticket = ticket;
    _loading = true;
    _rail = null;
    if (notify && mounted) setState(() {});
    pending.then((rail) {
      if (!mounted || _ticket != ticket) return;
      setState(() {
        _loading = false;
        _rail = rail;
      });
    });
  }

  Future<void> _add(RailItem item) async {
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
    await ref.read(smallBasketProvider.notifier).add(id);
    if (!mounted) return;
    if (ref.read(smallBasketProvider).value?.notice != null) return;
    final size = item.sizes.where((option) => option.id == id).firstOrNull;
    setState(() {
      _line = AddedLine(
        image: item.flatImage ?? item.image,
        color: item.color,
        size: size?.name ?? '',
        code: item.code,
      );
    });
    _take(pending, notify: true);
  }

  void _openProduct(String code) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push('/product/$code');
  }

  void _openCart() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go('/cart');
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.8;
    final rail = _rail;
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.backgroundBase,
          boxShadow: AppShadows.top,
        ),
        child: Column(
          children: [
            _Header(line: _line, onCart: _openCart),
            Expanded(
              child: _loading
                  ? const Center(child: AppLoader())
                  : _Products(rail: rail, onOpen: _openProduct, onAdd: _add),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.line, required this.onCart});

  final AddedLine line;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.controlBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s20),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              height: 42,
              child: ColoredBox(
                color: AppColors.backgroundSecondary,
                child: AppImage(line.image, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppText.addedToCart.toUpperCase(),
                    style: AppTextStyles.textS,
                  ),
                  if (line.color.isNotEmpty || line.size.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s4),
                    if (line.color.isNotEmpty)
                      Text(
                        '${AppText.colorLabel} ${line.color}'.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardNameXs,
                      ),
                    if (line.size.isNotEmpty) ...[
                      if (line.color.isNotEmpty)
                        const SizedBox(height: AppSpacing.s2),
                      Text(
                        '${AppText.sizeLabel} ${line.size}'.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardNameXs,
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            TextButton(
              key: const Key('added-go-cart'),
              onPressed: onCart,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                minimumSize: const Size(44, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
              ),
              child: Text(
                AppText.goCart.toUpperCase(),
                style: AppTextStyles.textS.copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Products extends StatelessWidget {
  const _Products({
    required this.rail,
    required this.onOpen,
    required this.onAdd,
  });

  final ProductRail? rail;
  final ValueChanged<String> onOpen;
  final ValueChanged<RailItem> onAdd;

  @override
  Widget build(BuildContext context) {
    final items = rail?.items ?? const <RailItem>[];
    if (items.isEmpty) return const SizedBox.expand();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s24,
              AppSpacing.s20,
              AppSpacing.s16,
            ),
            child: Text(
              rail!.title.toUpperCase(),
              style: AppTextStyles.buttonS,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            0,
            AppSpacing.s20,
            AppSpacing.s24,
          ),
          sliver: SliverLayoutBuilder(
            builder: (context, constraints) {
              const columns = 3;
              const gap = AppSpacing.s8;
              final width =
                  (constraints.crossAxisExtent - gap * (columns - 1)) / columns;
              final imageHeight = width * 216 / 165;
              const textHeight = 10.0 * 2 + AppSpacing.s2 + 10;
              final ratio = width / (imageHeight + AppSpacing.s8 + textHeight);
              return SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: gap,
                  mainAxisSpacing: AppSpacing.s16,
                  childAspectRatio: ratio,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      _Card(item: items[index], onOpen: onOpen, onAdd: onAdd),
                  childCount: items.length,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card({required this.item, required this.onOpen, required this.onAdd});

  final RailItem item;
  final ValueChanged<String> onOpen;
  final ValueChanged<RailItem> onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canAdd = item.sizes.any((size) => size.available);
    final inCart = basketHasAny(ref.watch(cartOfferIdsProvider), [
      item.productId,
      for (final size in item.sizes) size.id,
    ]);
    final old = item.oldPrice;
    final showOld = old != null && item.price != null && old != item.price;
    final photo = item.flatImage ?? item.image;
    return GestureDetector(
      onTap: item.code == null ? null : () => onOpen(item.code!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 165 / 216,
            child: ColoredBox(
              color: AppColors.backgroundSecondary,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(photo, placeholder: const SizedBox.shrink()),
                  if (item.productId case final id?)
                    Positioned(
                      top: AppSpacing.s8,
                      right: AppSpacing.s8,
                      child: WishHeart(
                        productId: id,
                        imageUrl: photo,
                        frameAspect: 165 / 216,
                      ),
                    ),
                  if (canAdd || inCart)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: IconButton(
                          key: Key('added-add-${item.code}'),
                          onPressed: () => onAdd(item),
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          constraints: const BoxConstraints.tightFor(
                            width: 24,
                            height: 24,
                          ),
                          icon: SvgPicture.asset(
                            inCart
                                ? 'assets/icons/check.svg'
                                : 'assets/icons/product_plus.svg',
                            width: inCart ? 12 : 16,
                            height: inCart ? 12 : 16,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            item.name.toUpperCase(),
            maxLines: 2,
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
                Flexible(
                  child: Text(
                    formatRubles(old),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardNameXs.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
