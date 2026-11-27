import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/widget_catalog.dart';
import 'web_pages.dart';
import 'webview_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(theme: AppTheme.light, home: const WidgetCatalog());
  }
}

class WebPageList extends StatelessWidget {
  const WebPageList({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = <String>[];
    for (final page in webPages) {
      if (!groups.contains(page.group)) groups.add(page.group);
    }
    return Scaffold(
      body: ListView(
        children: [
          for (final group in groups) ...[
            ListTile(title: Text(group)),
            for (final page in webPages.where((page) => page.group == group))
              ListTile(
                title: Text(page.title),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          WebViewScreen(title: page.title, path: page.path),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}
