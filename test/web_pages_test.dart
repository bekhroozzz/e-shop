import 'package:flutter_test/flutter_test.dart';
import 'package:idol/web_pages.dart';
import 'package:idol/webview_screen.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  const base = 'https://test01.idol.ru';

  test('path resolves against API base', () {
    expect(
      pageUrl(base, '/shops/').toString(),
      'https://test01.idol.ru/shops/',
    );
    expect(
      pageUrl(base, '/shops/', short: true).toString(),
      'https://test01.idol.ru/shops/?short=true',
    );
  });

  test('only the base host stays in the webview', () {
    final root = Uri.parse(base);
    expect(opensInWebView(root, pageUrl(base, '/contacts/')), isTrue);
    expect(opensInWebView(root, Uri.parse('https://yandex.ru/maps')), isFalse);
    expect(opensInWebView(root, Uri.parse('tel:+74951234567')), isFalse);
  });

  test('pages are relative paths', () {
    expect(webPages.map((page) => page.path), everyElement(startsWith('/')));
  });

  test('network error is only the main frame', () {
    expect(
      isMainFrameNetworkError(
        const WebResourceError(
          errorCode: -2,
          description: 'net',
          errorType: WebResourceErrorType.hostLookup,
          isForMainFrame: true,
        ),
      ),
      isTrue,
    );
    expect(
      isMainFrameNetworkError(
        const WebResourceError(
          errorCode: -2,
          description: 'net',
          errorType: WebResourceErrorType.hostLookup,
          isForMainFrame: false,
        ),
      ),
      isFalse,
    );
  });
}
