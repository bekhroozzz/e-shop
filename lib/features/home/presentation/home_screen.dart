import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_error.dart';
import '../../../core/api/generated/catalog/models/product2.dart';
import '../../../core/api/generated/pages/models/linked_media_pair.dart';
import '../../../core/api/generated/pages/models/look_collection_item_second_animation.dart';
import '../../../core/api/generated/pages/models/media_with_padding_block_view_media.dart';
import '../../../core/api/generated/pages/models/page_blocks_item.dart';
import '../../../core/api/generated/pages/models/two_photos_block_view_orientation.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/home_header.dart';
import '../../../core/widgets/product_card.dart';
import '../../../web_pages.dart';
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
        return _HomeView(blocks: blocks);
      },
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.blocks});

  final List<MainPageSlideBlocksItem> blocks;

  @override
  Widget build(BuildContext context) {
    final first = blocks.first;
    final rest = blocks.skip(1);
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          if (first is BigMediaBlock)
            _Hero(block: first)
          else
            _Block(block: first),
          for (final block in rest) ...[
            const SizedBox(height: AppSpacing.s20),
            _Block(block: block),
          ],
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.block});

  final BigMediaBlock block;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: width / AppSpacing.heroAspect,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _RemoteImage(
            url: _pairUrl(block.media),
            onTap: () => _open(context, block.link),
          ),
          const Align(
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
          ),
          SafeArea(
            bottom: false,
            child: HomeHeader(
              onLocation: () {},
              onWomen: () => context.go('/catalog'),
              onMen: () => context.go('/menu'),
              onLookbooks: () => context.go('/menu'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.block});

  final MainPageSlideBlocksItem block;

  @override
  Widget build(BuildContext context) {
    return switch (block) {
      final BigMediaBlock block => SizedBox(
        height: AppSpacing.bannerHeight,
        width: double.infinity,
        child: _RemoteImage(
          url: _pairUrl(block.media),
          onTap: () => _open(context, block.link),
        ),
      ),
      final TwoPhotosBlockView block => _TwoPhotos(block: block),
      final ProductCollectionBlockView block => _Collection(block: block),
      _ => const SizedBox.shrink(),
    };
  }
}

class _TwoPhotos extends StatelessWidget {
  const _TwoPhotos({required this.block});

  final TwoPhotosBlockView block;

  @override
  Widget build(BuildContext context) {
    final vertical =
        block.orientation == TwoPhotosBlockViewOrientation.vertical;
    final children = [
      for (final photo in block.photos)
        Expanded(
          child: _RemoteImage(
            url: _linkedUrl(photo),
            onTap: () => _open(context, photo.link),
          ),
        ),
    ];
    return SizedBox(
      height: AppSpacing.bannerHeight / 2,
      child: vertical
          ? Column(children: _spaced(children))
          : Row(children: _spaced(children)),
    );
  }

  List<Widget> _spaced(List<Widget> children) {
    return [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0)
          const SizedBox(width: AppSpacing.s12, height: AppSpacing.s12),
        children[i],
      ],
    ];
  }
}

class _Collection extends StatelessWidget {
  const _Collection({required this.block});

  final ProductCollectionBlockView block;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Text(block.title, style: AppTextStyles.h1),
        ),
        const SizedBox(height: AppSpacing.s16),
        SizedBox(
          height: 340,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            itemCount: block.products.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.s8),
            itemBuilder: (context, index) {
              final product = block.products[index].linkedProducts.firstOrNull;
              if (product == null) return const SizedBox.shrink();
              return SizedBox(
                width: AppSpacing.productCardWidth,
                child: GestureDetector(
                  onTap: product.code == null
                      ? null
                      : () => context.push('/product/${product.code}'),
                  child: ProductCard(
                    name: product.name,
                    price: product.price == null
                        ? ''
                        : formatRubles(product.price!),
                    oldPrice:
                        product.oldPrice == null ||
                            product.oldPrice == product.price
                        ? null
                        : formatRubles(product.oldPrice!),
                    badges: [for (final label in product.labels) label.name],
                    image: _RemoteImage(url: _cardImage(product)),
                  ),
                ),
              );
            },
          ),
        ),
        if (block.buttonText != null) ...[
          const SizedBox(height: AppSpacing.s16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: AppButton(
              label: block.buttonText!,
              view: AppButtonView.border,
              onPressed: () => _open(context, block.link),
            ),
          ),
        ],
      ],
    );
  }
}

class _RemoteImage extends StatelessWidget {
  const _RemoteImage({required this.url, this.onTap});

  final String? url;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final image = url == null
        ? const ColoredBox(color: AppColors.backgroundSecondary)
        : Image.network(
            url!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) =>
                const ColoredBox(color: AppColors.backgroundSecondary),
          );
    return GestureDetector(onTap: onTap, child: image);
  }
}

String formatRubles(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '$buffer ₽';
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

String? _cardImage(Product2 product) {
  final images = product.images;
  final set = images.small ?? images.medium ?? images.large;
  if (set == null || set.isEmpty) return null;
  return set.first.src;
}

void _open(BuildContext context, String? link) {
  if (link == null || link.isEmpty) return;
  context.go('/catalog');
}
