import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/photo_ink.dart';
import '../../web_pages.dart';
import 'wishlist_controller.dart';

/// Outline heart, or a filled one when this color is already saved.
/// Sits 8px from the photo's top-right; the extra hit area grows down-left.
class WishHeart extends ConsumerWidget {
  const WishHeart({
    super.key,
    required this.productId,
    required this.imageUrl,
    required this.frameAspect,
  });

  /// Color id, the same one `POST /api/catalog/favorite-products` stores.
  final int productId;
  final String? imageUrl;
  final double frameAspect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved =
        ref.watch(favoriteIdsProvider).asData?.value.contains(productId) ??
        false;
    final link = imageUrl;
    return PhotoInk(
      urls: [if (link != null && link.isNotEmpty) link],
      spot: PhotoSpot.topRight,
      frameAspect: frameAspect,
      fallback: AppColors.textPrimary,
      builder: (context, ink) {
        final icon = saved
            ? Icon(Icons.favorite, size: 16, color: ink)
            : SvgPicture.asset(
                'assets/icons/product_heart.svg',
                width: 17,
                height: 15,
                colorFilter: photoInkFilter(ink),
              );
        return Semantics(
          button: true,
          label: AppText.wishlist,
          child: GestureDetector(
            key: Key('wish-heart-$productId'),
            onTap: () => _toggle(ref),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 32,
              height: 32,
              child: Align(alignment: Alignment.topRight, child: icon),
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggle(WidgetRef ref) async {
    try {
      await ref.read(favoriteIdsProvider.notifier).toggle(productId);
    } on ApiException {
      // The heart stays with the last list that did save.
    }
  }
}
