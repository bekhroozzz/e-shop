import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error.dart';
import '../../core/api/generated/catalog/models/linked_products.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/product_card.dart';
import '../../web_pages.dart';
import '../cart/basket_controller.dart';
import '../cart/size_sheet.dart';
import 'catalog_controller.dart';
import 'catalog_query.dart';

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
  var _oneColumn = false;

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final bottom = MediaQuery.paddingOf(context).bottom;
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
            oneColumn: _oneColumn,
            onBack: () => context.pop(),
            onLayout: () => setState(() => _oneColumn = !_oneColumn),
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
            child: Stack(
              children: [
                ListView(
                  padding: EdgeInsets.only(
                    bottom: AppSpacing.tabBarHeight + bottom,
                  ),
                  children: _blocks(view, _oneColumn),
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
    required this.oneColumn,
    required this.onBack,
    required this.onLayout,
    required this.onFilters,
  });

  final String title;
  final bool showBack;
  final bool oneColumn;
  final VoidCallback onBack;
  final VoidCallback onLayout;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.navBarHeight,
      child: Row(
        children: [
          _IconTap(icon: Icons.arrow_back, onTap: showBack ? onBack : null),
          Expanded(
            child: Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h3,
            ),
          ),
          _IconTap(
            icon: oneColumn ? Icons.crop_square : Icons.grid_view,
            onTap: onLayout,
          ),
          _IconTap(icon: Icons.tune, onTap: onFilters),
        ],
      ),
    );
  }
}

class _IconTap extends StatelessWidget {
  const _IconTap({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      icon: Icon(
        icon,
        size: AppSpacing.tabIcon,
        color: onTap == null ? AppColors.backgroundBase : AppColors.textPrimary,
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
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        itemCount: tags.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.s16),
        itemBuilder: (context, index) {
          final tag = tags[index];
          return InkWell(
            onTap: view.refreshing
                ? null
                : () => ref
                      .read(catalogProvider(scope).notifier)
                      .openSection(tag.url),
            child: Center(
              child: Text(
                tag.title.toUpperCase(),
                style:
                    (tag.selected
                            ? AppTextStyles.textMSemibold
                            : AppTextStyles.textM)
                        .copyWith(
                          color: tag.selected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
              ),
            ),
          );
        },
      ),
    );
  }
}

List<Widget> _blocks(CatalogView view, bool oneColumn) {
  final products = view.products;
  if (products.isEmpty) return const [SizedBox(height: AppSpacing.s40)];
  if (oneColumn) {
    return [
      for (final product in products)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            0,
            AppSpacing.s20,
            AppSpacing.s20,
          ),
          child: _Card(product: product),
        ),
    ];
  }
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
    if (template.view == 'one_long') {
      for (final product in chunk) {
        blocks.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              0,
              AppSpacing.s20,
              AppSpacing.s20,
            ),
            child: _Card(product: product),
          ),
        );
      }
    } else {
      blocks.add(_pairs(chunk));
    }
  }
  return blocks;
}

Widget _pairs(List<LinkedProducts> products) {
  final rows = <Widget>[];
  for (var i = 0; i < products.length; i += 2) {
    rows.add(
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          0,
          AppSpacing.s20,
          AppSpacing.s20,
        ),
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

class _Card extends ConsumerWidget {
  const _Card({required this.product});

  final LinkedProducts product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = product.linkedProducts.firstOrNull;
    if (item == null) return const SizedBox.shrink();
    final card = ProductCard(
      name: item.name,
      price: item.price == null ? '' : formatRubles(item.price!),
      oldPrice: item.oldPrice == null || item.oldPrice == item.price
          ? null
          : formatRubles(item.oldPrice!),
      badges: [for (final label in item.labels) label.name],
      caption: product.moreColors > 0
          ? counted(product.moreColors, 'цвет', 'цвета', 'цветов')
          : null,
      image: _Photo(url: productImage(item)),
    );
    final canAdd = item.sizes.any((size) => size.available);
    return Stack(
      children: [
        GestureDetector(
          onTap: item.code == null
              ? null
              : () => context.push('/product/${item.code}'),
          child: card,
        ),
        if (canAdd)
          Positioned(
            right: 0,
            bottom: 0,
            child: SizedBox(
              width: 44,
              height: 44,
              child: IconButton(
                onPressed: () => _pickSize(context, ref),
                padding: EdgeInsets.zero,
                icon: SvgPicture.asset(
                  'assets/icons/product_plus.svg',
                  width: 16,
                  height: 16,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _pickSize(BuildContext context, WidgetRef ref) async {
    final item = product.linkedProducts.firstOrNull;
    if (item == null) return;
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
    await ref.read(basketProvider.notifier).add(id);
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return const ColoredBox(color: AppColors.backgroundSecondary);
    }
    return Image.network(
      url!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) =>
          const ColoredBox(color: AppColors.backgroundSecondary),
    );
  }
}
