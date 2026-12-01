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
    final indicator = tester.getRect(find.byKey(AppTabBar.indicatorKey));
    expect(indicator.height, 40);
    expect(indicator.width, closeTo((280 - 8) / 5, 0.01));
    expect(indicator.left, closeTo(pill.left + 4, 0.01));
    expect(indicator.top, closeTo(pill.top + 4, 0.01));
    expect(_viewHeight(tester) - pill.bottom, AppSpacing.tabBarBottom);

    await expectLater(
      find.byKey(AppTabBar.pillKey),
      matchesGoldenFile('goldens/app_tab_bar.png'),
    );
  });

  testWidgets('the active circle rolls toward the new tab', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final index = ValueNotifier(0);
    addTearDown(index.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: const SizedBox.shrink(),
          bottomNavigationBar: ValueListenableBuilder<int>(
            valueListenable: index,
            builder: (context, value, _) =>
                AppTabBar(index: value, onTap: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final start = tester.getTopLeft(find.byKey(AppTabBar.indicatorKey)).dx;

    index.value = 4;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    final mid = tester.getTopLeft(find.byKey(AppTabBar.indicatorKey)).dx;
    expect(mid, greaterThan(start + 20));

    await tester.pumpAndSettle();
    final end = tester.getTopLeft(find.byKey(AppTabBar.indicatorKey)).dx;
    expect(end, greaterThan(mid));
    final pill = tester.getRect(find.byKey(AppTabBar.pillKey));
    final indicator = tester.getRect(find.byKey(AppTabBar.indicatorKey));
    expect(indicator.right, closeTo(pill.right - 4, 0.01));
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

Future<void> _pump(
  WidgetTester tester, {
  required double bottom,
  int index = 0,
  bool settle = true,
}) async {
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
        bottomNavigationBar: AppTabBar(index: index, onTap: (_) {}),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}
