import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/core/widgets/app_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tab bar matches the redesign pill', (tester) async {
    await _pump(tester, bottom: 0);

    expect(tester.getSize(find.byKey(AppTabBar.pillKey)), const Size(280, 48));
    expect(tester.getSize(find.byType(SvgPicture).at(0)), const Size(24, 24));
    expect(tester.getSize(find.byType(SvgPicture).at(2)).width, lessThan(24));

    final hit = tester.getSize(
      find
          .descendant(
            of: find.byKey(AppTabBar.pillKey),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    expect(hit.width, greaterThanOrEqualTo(44));
    expect(hit.height, greaterThanOrEqualTo(44));

    final pill = tester.getRect(find.byKey(AppTabBar.pillKey));
    expect(_viewHeight(tester) - pill.bottom, AppSpacing.tabBarBottom);

    await expectLater(
      find.byKey(AppTabBar.pillKey),
      matchesGoldenFile('goldens/app_tab_bar.png'),
    );
  });

  testWidgets('a taller system bar lifts the pill above the design gap', (
    tester,
  ) async {
    const safe = 48.0;
    await _pump(tester, bottom: safe);
    final pill = tester.getRect(find.byKey(AppTabBar.pillKey));
    expect(_viewHeight(tester) - pill.bottom, safe);
  });
}

double _viewHeight(WidgetTester tester) =>
    tester.view.physicalSize.height / tester.view.devicePixelRatio;

Future<void> _pump(WidgetTester tester, {required double bottom}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 800);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) {
        final data = MediaQuery.of(context);
        return MediaQuery(
          data: data.copyWith(padding: EdgeInsets.only(bottom: bottom)),
          child: child!,
        );
      },
      home: Scaffold(
        body: const SizedBox.shrink(),
        bottomNavigationBar: AppTabBar(index: 0, onTap: (_) {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
