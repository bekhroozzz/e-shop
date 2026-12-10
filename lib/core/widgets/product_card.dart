import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';

/// App product card from UIKIT. Image ratio is the 194×260 frame.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    this.oldPrice,
    this.badges = const [],
    this.caption,
    this.image,
    this.action,
  });

  final String name;
  final String price;
  final String? oldPrice;
  final List<String> badges;
  final String? caption;
  final Widget? image;

  /// Plus or check beside the price. Omitted on cards that cannot be bought.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 194 / 260,
            child: Stack(
              children: [
                Positioned.fill(
                  child:
                      image ??
                      const ColoredBox(color: AppColors.backgroundSecondary),
                ),
                Positioned(
                  left: AppSpacing.s8,
                  top: AppSpacing.s8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [for (final badge in badges) AppBadge(badge)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s8,
              0,
              AppSpacing.s8,
              AppSpacing.s16,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name.toUpperCase(), style: AppTextStyles.cardNameS),
                      const SizedBox(height: AppSpacing.s4),
                      Row(
                        children: [
                          Text(price, style: AppTextStyles.cardPrice),
                          if (oldPrice != null) ...[
                            const SizedBox(width: AppSpacing.s8),
                            Text(oldPrice!, style: AppTextStyles.cardPriceOld),
                          ],
                        ],
                      ),
                      if (caption != null) ...[
                        const SizedBox(height: AppSpacing.s4),
                        Text(caption!, style: AppTextStyles.caption),
                      ],
                    ],
                  ),
                ),
                ?action,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
