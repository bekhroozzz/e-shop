import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error.dart';
import '../../core/api/generated/catalog/models/linked_products.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../core/widgets/product_card.dart';
import '../../web_pages.dart';
import '../cart/basket.dart';
import '../cart/basket_controller.dart';
import '../cart/basket_mark.dart';
import '../cart/size_sheet.dart';
import '../cart/wish_heart.dart';
import 'catalog_controller.dart';
import 'catalog_query.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _timer;
  String _draft = '';
  String _query = '';

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(searchHistoryProvider).value ?? const <String>[];
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: SizedBox(
              height: AppSpacing.navBarHeight,
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        size: AppSpacing.tabIcon,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      AppText.search.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h3,
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: SizedBox(
              height: 44,
              child: TextField(
                controller: _controller,
                autofocus: true,
                style: AppTextStyles.textM,
                cursorColor: AppColors.textPrimary,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: AppText.searchHint,
                  hintStyle: AppTextStyles.textM.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: _draft.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _timer?.cancel();
                            _controller.clear();
                            setState(() {
                              _draft = '';
                              _query = '';
                            });
                          },
                          icon: const Icon(Icons.close, size: 18),
                        ),
                  border: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.controlBorder),
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.controlBorder),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.textPrimary),
                  ),
                ),
                onChanged: (value) {
                  setState(() => _draft = value);
                  _timer?.cancel();
                  _timer = Timer(const Duration(milliseconds: 400), () {
                    if (mounted) setState(() => _query = value.trim());
                  });
                },
                onSubmitted: _openResults,
              ),
            ),
          ),
          Expanded(child: _query.isEmpty ? _idle(history) : _typing()),
        ],
      ),
    );
  }

  Widget _idle(List<String> history) {
    final popular = ref.watch(popularProvider);
    return AppRefresh(
      onRefresh: () => refreshPage(
        ref,
        () => ref.refresh(popularProvider.future).then((_) {}),
      ),
      child: ListView(
        physics: appRefreshPhysics,
        padding: EdgeInsets.only(
          bottom:
              MediaQuery.paddingOf(context).bottom + AppSpacing.tabBarHeight,
        ),
        children: [
          if (history.isNotEmpty) ...[
            _heading(AppText.youSearched),
            for (final item in history) _line(item, () => _openResults(item)),
            _line(AppText.clearHistory, () {
              ref.read(searchHistoryProvider.notifier).clear();
            }),
          ],
          popular.when(
            skipLoadingOnReload: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.s40),
              child: Center(child: AppLoader()),
            ),
            error: (error, _) => AppErrorState(
              message: error is ApiException
                  ? error.message
                  : AppText.requestFailed,
              onRetry: () => ref.invalidate(popularProvider),
            ),
            data: (products) => _products(AppText.interesting, products),
          ),
        ],
      ),
    );
  }

  Widget _typing() {
    final suggest = ref.watch(suggestProvider(_query));
    return suggest.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: AppLoader()),
      error: (error, _) => AppErrorState(
        message: error is ApiException ? error.message : AppText.requestFailed,
        onRetry: () => ref.invalidate(suggestProvider(_query)),
      ),
      data: (hit) {
        return AppRefresh(
          onRefresh: () => refreshPage(
            ref,
            () => ref.refresh(suggestProvider(_query).future).then((_) {}),
          ),
          child: ListView(
            physics: appRefreshPhysics,
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.paddingOf(context).bottom +
                  AppSpacing.tabBarHeight,
            ),
            children: [
              for (final section in hit.sections)
                _line(section.name, () => _openSection(section.url)),
              if (hit.products.isNotEmpty)
                _products(AppText.interesting, hit.products),
            ],
          ),
        );
      },
    );
  }

  Widget _products(String title, List<LinkedProducts> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(title),
        for (var i = 0; i < products.length; i += 2)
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
                Expanded(child: _SearchCard(product: products[i])),
                const SizedBox(width: AppSpacing.s20),
                Expanded(
                  child: i + 1 < products.length
                      ? _SearchCard(product: products[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s16,
        AppSpacing.s20,
        AppSpacing.s12,
      ),
      child: Text(text.toUpperCase(), style: AppTextStyles.textMSemibold),
    );
  }

  Widget _line(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 44,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Text(text.toUpperCase(), style: AppTextStyles.textM),
          ),
        ),
      ),
    );
  }

  void _openResults(String query) {
    final text = query.trim();
    if (text.isEmpty) return;
    ref.read(searchHistoryProvider.notifier).add(text);
    context.push(
      Uri(path: '/catalog/list', queryParameters: {'q': text}).toString(),
    );
  }

  void _openSection(String url) {
    context.push(
      Uri(
        path: '/catalog/list',
        queryParameters: {'path': catalogSection(url)},
      ).toString(),
    );
  }
}

class _SearchCard extends ConsumerWidget {
  const _SearchCard({required this.product});

  final LinkedProducts product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = product.linkedProducts.firstOrNull;
    if (item == null) return const SizedBox.shrink();
    final inCart = basketHasAny(ref.watch(cartOfferIdsProvider), [
      item.id,
      for (final size in item.sizes) size.id,
    ]);
    final canAdd = item.sizes.any((size) => size.available);
    final url = productImage(item);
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
        badges: [for (final label in item.labels) label.name],
        imageUrl: url,
        heart: WishHeart(
          productId: item.id,
          imageUrl: url,
          frameAspect: ProductCard.photoAspect,
        ),
        image: AppImage(url),
        action: canAdd || inCart
            ? BasketAddButton(
                inCart: inCart,
                onPressed: () => addProductSizes(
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
                ),
              )
            : null,
      ),
    );
  }
}
