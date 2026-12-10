import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_nav_bar.dart';
import 'web_pages.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({
    super.key,
    required this.title,
    required this.path,
    this.short = true,
  });

  final String title;
  final String path;
  final bool short;

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final Uri _base = Uri.parse(AppConfig.apiBaseUrl);
  late final WebViewController _controller;
  var _loading = true;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _loading = true;
              _failed = false;
            });
          },
          onPageFinished: (_) {
            if (!mounted || _failed) return;
            setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (!isMainFrameNetworkError(error) || !mounted) return;
            setState(() {
              _failed = true;
              _loading = false;
            });
          },
          onNavigationRequest: _onNavigate,
        ),
      );

    final initial = pageUrl(
      AppConfig.apiBaseUrl,
      widget.path,
      short: widget.short,
    );
    if (opensInWebView(_base, initial)) {
      _controller.loadRequest(initial);
    } else {
      _loading = false;
      _failed = true;
    }
  }

  NavigationDecision _onNavigate(NavigationRequest request) {
    if (!request.isMainFrame) return NavigationDecision.navigate;
    final target = Uri.tryParse(request.url);
    if (target != null && opensInWebView(_base, target)) {
      if (widget.short && target.queryParameters['short'] != 'true') {
        _controller.loadRequest(
          target.replace(
            queryParameters: {...target.queryParameters, 'short': 'true'},
          ),
        );
        return NavigationDecision.prevent;
      }
      return NavigationDecision.navigate;
    }
    if (target != null &&
        const ['https', 'tel', 'mailto'].contains(target.scheme)) {
      launchUrl(target, mode: LaunchMode.externalApplication);
    }
    return NavigationDecision.prevent;
  }

  void _retry() {
    setState(() {
      _failed = false;
      _loading = true;
    });
    _controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: SafeArea(
        child: Column(
          children: [
            AppNavBar(
              title: widget.title,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/profile'),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppText.networkError),
            const SizedBox(height: 16),
            FilledButton(onPressed: _retry, child: const Text(AppText.retry)),
          ],
        ),
      );
    }
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_loading) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

bool isMainFrameNetworkError(WebResourceError error) {
  if (error.isForMainFrame == false) return false;
  final type = error.errorType;
  if (type == null) return error.isForMainFrame == true;
  return type == WebResourceErrorType.connect ||
      type == WebResourceErrorType.hostLookup ||
      type == WebResourceErrorType.timeout ||
      type == WebResourceErrorType.io ||
      type == WebResourceErrorType.failedSslHandshake;
}
