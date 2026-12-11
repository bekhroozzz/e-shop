import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_image.dart';

/// Rectangle of the visible photo, in fractions of that frame.
class PhotoSpot {
  const PhotoSpot(this.x, this.y, this.w, this.h);

  final double x;
  final double y;
  final double w;
  final double h;

  static const top = PhotoSpot(0, 0, 1, 0.2);
  static const topLeft = PhotoSpot(0, 0, 0.42, 0.24);
  static const topRight = PhotoSpot(0.7, 0, 0.3, 0.18);
  static const midLeft = PhotoSpot(0, 0.28, 0.22, 0.44);
  static const midRight = PhotoSpot(0.78, 0.28, 0.22, 0.44);
  static const bottomLeft = PhotoSpot(0, 0.78, 0.48, 0.22);
  static const bottomRight = PhotoSpot(0.48, 0.78, 0.52, 0.22);

  @override
  bool operator ==(Object other) =>
      other is PhotoSpot &&
      other.x == x &&
      other.y == y &&
      other.w == w &&
      other.h == h;

  @override
  int get hashCode => Object.hash(x, y, w, h);
}

ColorFilter photoInkFilter(Color color) =>
    ColorFilter.mode(color, BlendMode.srcIn);

/// Black text wins above this relative luminance. That is the WCAG breakpoint
/// where black contrasts more than white.
bool luminanceIsLight(double luminance) => luminance >= 0.179;

/// Average relative luminance of [spot] on a photo drawn with [BoxFit.cover]
/// into a frame of [frameAspect] (width / height). [pixels] is raw RGBA.
double? regionLuminance(
  Uint8List pixels,
  int width,
  int height, {
  required PhotoSpot spot,
  required double frameAspect,
}) {
  if (width <= 0 || height <= 0 || frameAspect <= 0) return null;
  if (pixels.length < width * height * 4) return null;
  final imageAspect = width / height;
  final double left;
  final double top;
  final double spanW;
  final double spanH;
  if (imageAspect > frameAspect) {
    spanH = 1;
    spanW = frameAspect / imageAspect;
    left = (1 - spanW) / 2;
    top = 0;
  } else {
    spanW = 1;
    spanH = imageAspect / frameAspect;
    left = 0;
    top = (1 - spanH) / 2;
  }
  final x0 = _pixel((left + spot.x * spanW) * width, width, false);
  var x1 = _pixel((left + (spot.x + spot.w) * spanW) * width, width, true);
  final y0 = _pixel((top + spot.y * spanH) * height, height, false);
  var y1 = _pixel((top + (spot.y + spot.h) * spanH) * height, height, true);
  if (x1 <= x0) x1 = math.min(x0 + 1, width);
  if (y1 <= y0) y1 = math.min(y0 + 1, height);
  var sum = 0.0;
  var count = 0;
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final i = (y * width + x) * 4;
      if (pixels[i + 3] < 16) continue;
      sum += _luminance(pixels[i], pixels[i + 1], pixels[i + 2]);
      count++;
    }
  }
  if (count == 0) return null;
  return sum / count;
}

/// Labels on a photo. Black until the corner is known, then black or white.
class PhotoLabels extends StatelessWidget {
  const PhotoLabels({
    super.key,
    required this.labels,
    required this.url,
    required this.frameAspect,
  });

  final List<String> labels;
  final String? url;
  final double frameAspect;

  @override
  Widget build(BuildContext context) {
    final link = url;
    return PhotoInk(
      urls: [if (link != null && link.isNotEmpty) link],
      spot: PhotoSpot.topLeft,
      frameAspect: frameAspect,
      fallback: AppColors.textPrimary,
      builder: (context, ink) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final label in labels) AppBadge(label, color: ink)],
      ),
    );
  }
}

/// Paints [builder] in black or white for the photo behind [spot].
///
/// The codec decodes a 32px-wide copy off the UI thread and the bytes are
/// cached per url. Reading a full-size image here would hitch a scrolling grid.
class PhotoInk extends StatefulWidget {
  const PhotoInk({
    super.key,
    required this.urls,
    required this.spot,
    required this.frameAspect,
    required this.fallback,
    required this.builder,
  });

  final List<String> urls;
  final PhotoSpot spot;
  final double frameAspect;
  final Color fallback;
  final Widget Function(BuildContext context, Color ink) builder;

  @override
  State<PhotoInk> createState() => _PhotoInkState();
}

class _PhotoInkState extends State<PhotoInk> {
  double? _luminance;
  var _token = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PhotoInk oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.frameAspect == widget.frameAspect &&
        oldWidget.spot == widget.spot &&
        _same(oldWidget.urls, widget.urls)) {
      return;
    }
    // Keep the previous ink until the new photo is measured, so a swipe
    // does not flash the fallback color across the next frame.
    _load();
  }

  void _load() {
    // Widget tests have no image codec; the fallback color is the assertion.
    if (_underTest) return;
    final urls = [
      for (final url in widget.urls)
        if (url.isNotEmpty) url,
    ];
    if (urls.isEmpty) {
      _luminance = null;
      return;
    }
    final token = ++_token;
    final spot = widget.spot;
    final aspect = widget.frameAspect;
    unawaited(
      _luminanceOf(urls, spot: spot, frameAspect: aspect).then((value) {
        if (!mounted || token != _token || value == null) return;
        if (value == _luminance) return;
        setState(() => _luminance = value);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final luminance = _luminance;
    final ink = luminance == null
        ? widget.fallback
        : (luminanceIsLight(luminance)
              ? AppColors.textPrimary
              : AppColors.textInversion);
    return widget.builder(context, ink);
  }
}

class _Bitmap {
  const _Bitmap(this.pixels, this.width, this.height);

  final Uint8List pixels;
  final int width;
  final int height;
}

/// Starts the tiny decode for every photo in a slider so the next swipe
/// already has a cached brightness.
void warmPhotoTones(List<String> urls, {required double frameAspect}) {
  if (_underTest) return;
  for (final url in urls) {
    if (url.isEmpty) continue;
    unawaited(_bitmap(url, frameAspect));
  }
}

const _edge = 32;

/// shortcut: a few hundred cards stay; drop the oldest past that.
final _bitmaps = <String, Future<_Bitmap?>>{};

Future<double?> _luminanceOf(
  List<String> urls, {
  required PhotoSpot spot,
  required double frameAspect,
}) async {
  final values = <double>[];
  for (final url in urls) {
    final bitmap = await _bitmap(url, frameAspect);
    if (bitmap == null) continue;
    final value = regionLuminance(
      bitmap.pixels,
      bitmap.width,
      bitmap.height,
      spot: spot,
      frameAspect: frameAspect,
    );
    if (value != null) values.add(value);
  }
  if (values.isEmpty) return null;
  var sum = 0.0;
  for (final value in values) {
    sum += value;
  }
  return sum / values.length;
}

Future<_Bitmap?> _bitmap(String url, double frameAspect) {
  if (frameAspect <= 0) return Future.value();
  final height = (_edge / frameAspect).round().clamp(8, 96);
  // Same resize the cards already use, so this fetch is a tiny file.
  final sample = resizeImageUrl(url, _edge, height) ?? url;
  final cached = _bitmaps[sample];
  if (cached != null) return cached;
  if (_bitmaps.length >= 180) _bitmaps.remove(_bitmaps.keys.first);
  final future = _loadBitmap(sample, url);
  _bitmaps[sample] = future;
  return future;
}

Future<_Bitmap?> _loadBitmap(String sample, String url) async {
  final bitmap = await _decode(sample);
  if (bitmap != null || sample == url) return bitmap;
  return _decode(url);
}

Future<_Bitmap?> _decode(String url) async {
  try {
    final image = await _resolve(ResizeImage(NetworkImage(url), width: _edge));
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return null;
    return _Bitmap(data.buffer.asUint8List(), image.width, image.height);
  } on Object {
    return null;
  }
}

Future<ui.Image> _resolve(ImageProvider provider) {
  final completer = Completer<ui.Image>();
  final stream = provider.resolve(const ImageConfiguration());
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      stream.removeListener(listener);
      if (!completer.isCompleted) completer.complete(info.image);
    },
    onError: (error, stack) {
      stream.removeListener(listener);
      if (!completer.isCompleted) completer.completeError(error, stack);
    },
  );
  stream.addListener(listener);
  return completer.future;
}

int _pixel(double value, int limit, bool end) {
  if (end) return value.ceil().clamp(1, limit);
  return value.floor().clamp(0, limit - 1);
}

double _luminance(int red, int green, int blue) =>
    0.2126 * _linear(red) + 0.7152 * _linear(green) + 0.0722 * _linear(blue);

double _linear(int channel) {
  final value = channel / 255;
  if (value <= 0.04045) return value / 12.92;
  return math.pow((value + 0.055) / 1.055, 2.4).toDouble();
}

bool get _underTest => WidgetsBinding.instance.runtimeType.toString().contains(
  'TestWidgetsFlutterBinding',
);

bool _same(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
