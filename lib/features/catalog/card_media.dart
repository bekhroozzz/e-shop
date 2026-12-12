import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/widgets/app_image.dart';
import 'catalog_query.dart';

/// Card picture: muted looping video, or the photo slider (also the fallback
/// while the video loads or if it fails).
class CardMedia extends StatefulWidget {
  const CardMedia({super.key, required this.media, this.onPage});

  final CatalogCardMedia media;
  final ValueChanged<int>? onPage;

  @override
  State<CardMedia> createState() => _CardMediaState();
}

class _CardMediaState extends State<CardMedia> {
  VideoPlayerController? _video;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    final url = widget.media.video;
    if (url == null) return;
    final video = VideoPlayerController.networkUrl(Uri.parse(url));
    _video = video;
    video
        .initialize()
        .then((_) async {
          if (!mounted) return;
          await video.setVolume(0);
          await video.setLooping(true);
          await video.play();
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.media.urls;
    final video = _video;
    final slider = urls.length < 2
        ? AppImage(
            urls.firstOrNull,
            width: double.infinity,
            height: double.infinity,
          )
        : PageView.builder(
            itemCount: urls.length,
            onPageChanged: widget.onPage,
            itemBuilder: (context, index) => AppImage(
              urls[index],
              width: double.infinity,
              height: double.infinity,
            ),
          );
    if (video == null || _failed) return slider;
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: video,
      builder: (context, value, _) => !value.isInitialized || value.hasError
          ? slider
          : SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox.fromSize(
                  size: value.size,
                  child: VideoPlayer(video),
                ),
              ),
            ),
    );
  }
}
