import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Network image decoded at the size it is laid out, not at full resolution.
/// A missing url or a failed load shows [placeholder].
class AppImage extends StatelessWidget {
  const AppImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder = const ColoredBox(color: AppColors.backgroundSecondary),
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    final link = url;
    if (link == null || link.isEmpty) return placeholder;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final slot = width != null && width!.isFinite ? width! : box.maxWidth;
        return Image.network(
          link,
          width: width,
          height: height,
          fit: fit,
          cacheWidth: slot.isFinite ? (slot * ratio).round() : null,
          errorBuilder: (context, error, stackTrace) => placeholder,
        );
      },
    );
  }
}
