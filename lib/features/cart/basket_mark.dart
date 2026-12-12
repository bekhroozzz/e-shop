import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/catalog/models/product2.dart';
import '../../core/theme/app_theme.dart';
import 'added_sheet.dart';
import 'basket_controller.dart';

export 'added_sheet.dart' show AddedLine, showAddedSheet, startMayLike;
import 'size_sheet.dart';

/// Plus, or a check when this product is already in the cart.
/// Either one opens the size sheet.
class BasketAddButton extends StatelessWidget {
  const BasketAddButton({
    super.key,
    required this.inCart,
    required this.onPressed,
    this.contrast = false,
  });

  final bool inCart;
  final VoidCallback onPressed;

  /// White glyph composited with difference, so it stays visible on a photo.
  final bool contrast;

  @override
  Widget build(BuildContext context) {
    if (contrast) {
      return GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: ClipRect(
            child: RepaintBoundary(
              child: CustomPaint(
                size: const Size(16, 16),
                painter: _ContrastMarkPainter(check: inCart),
              ),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: 20,
      height: 20,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 20, height: 20),
        icon: SvgPicture.asset(
          inCart ? 'assets/icons/check.svg' : 'assets/icons/product_plus.svg',
          width: inCart ? 12 : 16,
          height: inCart ? 12 : 16,
        ),
      ),
    );
  }
}

/// Sizes for the shared sheet. A coming-soon or unavailable product
/// subscribes instead of adding, even when a size is marked available.
List<SizeOption> catalogSizes(Product2 product) {
  final onSale = product.available != false && product.saleSoon != true;
  return [
    for (final size in product.sizes)
      SizeOption(
        id: size.id,
        name: size.name,
        available: onSale && size.available,
        note: size.availableText,
      ),
  ];
}

/// Same add as the catalog card: pick a size, then `POST /api/basket/add`,
/// then the sheet. `linked/may_like/` runs in parallel with the add.
Future<void> addProductSizes(
  BuildContext context,
  WidgetRef ref,
  List<SizeOption> sizes, {
  AddedLine line = const AddedLine(),
}) async {
  final id = await showSizeSheet(context, sizes);
  if (!context.mounted || id == null) return;
  final pending = startMayLike(ref, line.code);
  await ref.read(smallBasketProvider.notifier).add(id);
  if (!context.mounted) return;
  if (ref.read(smallBasketProvider).value?.notice != null) return;
  final size = sizes.where((option) => option.id == id).firstOrNull;
  await showAddedSheet(
    context,
    line.copyWith(size: size?.name ?? ''),
    pending: pending,
  );
}

class _ContrastMarkPainter extends CustomPainter {
  const _ContrastMarkPainter({required this.check});

  final bool check;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..blendMode = BlendMode.difference,
    );
    if (check) {
      canvas.scale(size.width / 12, size.height / 12);
      final path = Path()
        ..moveTo(10.5268, 2.93875)
        ..lineTo(5.54402, 9.23276)
        ..lineTo(4.99775, 9.27748)
        ..lineTo(1.97027, 6.52522)
        ..lineTo(2.47477, 5.97027)
        ..lineTo(5.20518, 8.45246)
        ..lineTo(9.93875, 2.47322)
        ..close();
      canvas.drawPath(path, Paint()..color = const Color(0xFFFFFFFF));
    } else {
      canvas.scale(size.width / 16, size.height / 16);
      final bar = Paint()..color = const Color(0xFFFFFFFF);
      canvas.drawRect(const Rect.fromLTRB(7.66667, 4, 8.33333, 12), bar);
      canvas.drawRect(const Rect.fromLTRB(4, 7.66667, 12, 8.33333), bar);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ContrastMarkPainter oldDelegate) =>
      oldDelegate.check != check;
}
