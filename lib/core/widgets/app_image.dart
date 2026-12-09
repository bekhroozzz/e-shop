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
        final slotHeight = height != null && height!.isFinite
            ? height!
            : box.maxHeight;
        Image load(String src, ImageErrorWidgetBuilder onError) =>
            Image.network(
              src,
              width: width,
              height: height,
              fit: fit,
              cacheWidth: slot.isFinite ? (slot * ratio).round() : null,
              errorBuilder: onError,
            );
        Widget original() =>
            load(link, (context, error, stackTrace) => placeholder);
        if (!slot.isFinite || !slotHeight.isFinite) return original();
        final w = (slot * ratio).round();
        final h = (slotHeight * ratio).round();
        if (w <= 0 || h <= 0) return placeholder;
        final resized = resizeImageUrl(link, w, h);
        if (resized == link) return original();
        return load(resized!, (context, error, stackTrace) => original());
      },
    );
  }
}

/// Mirrors idol-frontend `resizeImageUrl`: points an upload url at the
/// `resize_cache` copy of the given size.
String? resizeImageUrl(String? url, num width, num height) {
  if (url == null || !url.contains('/upload/')) return url;
  if (!width.isFinite || !height.isFinite) return url;
  final w = width.round();
  final h = height.round();
  if (w <= 0 || h <= 0) return url;
  final q = url.indexOf('?');
  final path = q < 0 ? url : url.substring(0, q);
  final query = q < 0 ? '' : url.substring(q);
  final slash = path.lastIndexOf('/');
  if (slash <= 0 || slash == path.length - 1) return url;
  final dir = path.substring(0, slash);
  final parent = dir.substring(dir.lastIndexOf('/') + 1);
  if (RegExp(r'^\d+_\d+(?:_\d+)?$').hasMatch(parent)) return url;
  final result = '$dir/${w}_$h/${path.substring(slash + 1)}$query';
  return result.contains('/upload/resize_cache/')
      ? result
      : result.replaceFirst('/upload/', '/upload/resize_cache/');
}
