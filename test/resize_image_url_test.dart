import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/widgets/app_image.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const src =
      'https://test02.idol.ru/upload/items/2/id/id6251739929_2_01.webp?1784069405';

  test('inserts size folder and resize_cache, keeps query', () {
    expect(
      resizeImageUrl(src, 165, 248),
      'https://test02.idol.ru/upload/resize_cache/items/2/id/165_248/id6251739929_2_01.webp?1784069405',
    );
    expect(
      resizeImageUrl(
        'https://test02.idol.ru/upload/items/50/34/3421269626_50_00.webp?1788475943',
        100,
        140,
      ),
      'https://test02.idol.ru/upload/resize_cache/items/50/34/100_140/3421269626_50_00.webp?1788475943',
    );
  });

  test('rounds width and height', () {
    expect(
      resizeImageUrl(src, 180.4, 231.6),
      contains('/upload/resize_cache/items/2/id/180_232/'),
    );
  });

  test('leaves non-upload urls, null and empty string alone', () {
    const url = 'https://test02.idol.ru/static/file.webp';
    expect(resizeImageUrl(url, 165, 248), url);
    expect(resizeImageUrl(null, 165, 248), isNull);
    expect(resizeImageUrl('', 165, 248), '');
  });

  test('returns the original for invalid sizes', () {
    expect(resizeImageUrl(src, 0, 248), src);
    expect(resizeImageUrl(src, 165, -1), src);
    expect(resizeImageUrl(src, double.nan, 248), src);
    expect(resizeImageUrl(src, 165, double.infinity), src);
  });

  test('leaves urls without a file name or directory alone', () {
    const noSlash = 'file.webp?x=/upload/a';
    const noFile = 'https://cdn.idol.ru/upload/';
    expect(resizeImageUrl(noSlash, 165, 248), noSlash);
    expect(resizeImageUrl(noFile, 165, 248), noFile);
  });

  test('does not resize twice', () {
    const sized =
        'https://cdn.idol.ru/upload/resize_cache/items/2/id/700_900_1793976086/id6411087701_2_00.jpg';
    expect(resizeImageUrl(sized, 165, 248), sized);
    expect(
      resizeImageUrl(
        'https://cdn.idol.ru/upload/resize_cache/items/2/id/id6251739929_2_01.webp',
        165,
        248,
      ),
      'https://cdn.idol.ru/upload/resize_cache/items/2/id/165_248/id6251739929_2_01.webp',
    );
  });

  testWidgets('AppImage requests the resized url at device pixels', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(1000, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(width: 165, height: 248, child: AppImage(src)),
        ),
      ),
    );
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image).first);
    final provider = (image.image as ResizeImage).imageProvider as NetworkImage;
    expect(provider.url, contains('/upload/resize_cache/items/2/id/330_496/'));
  });
}
