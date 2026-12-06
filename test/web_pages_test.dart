import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/web_pages.dart';
import 'package:idol/webview_screen.dart';
import 'package:material_ui/material_ui.dart';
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
    expect(
      opensInWebView(root, Uri.parse('http://test01.idol.ru/contacts/')),
      isFalse,
    );
  });

  testWidgets('a payment link with a risky scheme is refused', (tester) async {
    dotenv.loadFromString(envString: 'API_BASE_URL=$base');
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );

    for (final link in [
      'intent://pay#Intent;end',
      'javascript:alert(1)',
      'http://other.test/pay',
      'http://test01.idol.ru/pay',
    ]) {
      await expectLater(
        openPaymentLink(context, link),
        throwsA(isA<ApiException>()),
        reason: link,
      );
    }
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
