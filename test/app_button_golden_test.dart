import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/core/widgets/app_button.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('primary button', (tester) async {
    final font = FontLoader(AppTextStyles.family)
      ..addFont(rootBundle.load('assets/fonts/Montserrat.ttf'));
    await font.load();

    await tester.binding.setSurfaceSize(const Size(200, 80));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: AppButton(label: AppText.buttonSample, onPressed: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(AppButton),
      matchesGoldenFile('goldens/app_button.png'),
    );
  });
}
