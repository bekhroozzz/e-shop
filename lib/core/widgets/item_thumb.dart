import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_image.dart';

/// Item photo with a quantity badge. [opacity] dims the photo only, [wash] veils it.
class ItemThumb extends StatelessWidget {
  const ItemThumb({
    super.key,
    required this.url,
    this.quantity = 1,
    this.opacity = 1,
    this.wash = false,
    this.onTap,
  });

  final String url;
  final int quantity;
  final double opacity;
  final bool wash;

  /// Gets the context of this thumb, so a tip can anchor to the tapped photo.
  final void Function(BuildContext anchor)? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap == null ? null : () => onTap!(context),
      child: SizedBox(
        width: AppSpacing.checkoutThumbW,
        height: AppSpacing.checkoutThumbH,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: opacity, child: AppImage(url)),
            if (wash) const ColoredBox(color: AppColors.imageWash),
            if (quantity > 1)
              Positioned(
                right: 0,
                bottom: 0,
                child: ColoredBox(
                  color: AppColors.backgroundSecondary,
                  child: SizedBox(
                    width: AppSpacing.s16,
                    child: Text(
                      '$quantity',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.textS.copyWith(
                        fontVariations: const [FontVariation.weight(600)],
                      ),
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
