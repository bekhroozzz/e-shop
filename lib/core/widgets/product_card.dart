import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'photo_ink.dart';

/// Product photo, name, and price for the catalog grid and the wishlist.
/// The frame is 165×216. A wide catalog card passes its own [aspect].
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    this.oldPrice,
    this.badges = const [],
    this.caption,
    this.image,
    this.imageUrl,
    this.aspect = photoAspect,
    this.heart,
    this.action,
  });

  static const photoAspect = 165 / 216;

  final String name;
  final String price;
  final String? oldPrice;
  final List<String> badges;
  final String? caption;
  final Widget? image;

  /// Photo behind the badges, sampled for black or white ink.
  final String? imageUrl;

  /// Frame ratio. Wide catalog cards pass 16/9.
  final double aspect;

  /// Wishlist control, placed 8px from the photo's top-right.
  final Widget? heart;

  /// Plus or check beside the price. Omitted on cards that cannot be bought.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final struck = AppTextStyles.cardNameXs.copyWith(
      color: AppColors.textPrimaryDisabled,
      decoration: TextDecoration.lineThrough,
    );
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
                  ?image,
                  if (badges.isNotEmpty)
                    Positioned(
                      left: AppSpacing.s12,
                      top: AppSpacing.s12,
                      child: PhotoLabels(
                        labels: badges,
                        url: imageUrl,
                        frameAspect: aspect,
                      ),
                    ),
                  if (heart != null)
                    Positioned(
                      top: AppSpacing.s8,
                      right: AppSpacing.s8,
                      child: heart!,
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
                          Text(oldPrice!, style: struck),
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
              ?action,
            ],
          ),
        ],
      ),
    );
  }
}
