import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/core/api/generated/pages/models/main_page_adjacent_slide.dart';
import 'package:idol/core/api/generated/pages/models/main_page_slide.dart';
import 'package:idol/core/format.dart';
import 'package:idol/core/widgets/app_loader.dart';
import 'package:idol/features/cart/basket.dart';
import 'package:idol/features/cart/basket_controller.dart';
import 'package:idol/features/home/presentation/home_controller.dart';
import 'package:idol/features/home/presentation/home_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('formats prices with a thousands gap', () {
    expect(formatRubles(8990), '8 990 ₽');
    expect(formatRubles(1000), '1 000 ₽');
  });

  test('coverflow enters from the far side and rests full size', () {
    final start = homeSlideShift(t: 0, direction: 1, entering: true);
    expect(start.x, 1);
    expect(start.scale, 0.86);
    expect(start.parallax, -0.08);
    final rest = homeSlideShift(t: 1, direction: 1, entering: true);
    expect(rest.x, 0);
    expect(rest.scale, 1);
    expect(rest.parallax, 0);
    final leave = homeSlideShift(t: 1, direction: 1, entering: false);
    expect(leave.x, -1);
    expect(leave.scale, 0.86);
    expect(leave.parallax, 0.08);
    final back = homeSlideShift(t: 0, direction: -1, entering: true);
    expect(back.x, -1);
    expect(back.scale, 0.86);
  });

  testWidgets('shows a loader', (tester) async {
    await tester.pumpWidget(_app((_) => Completer<MainPageSlide>().future));
    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('shows an error and retries', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _app((_) async {
        calls += 1;
        throw ApiException(AppText.networkError);
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppText.networkError), findsOneWidget);
    final before = calls;
    await tester.tap(find.text(AppText.retry.toUpperCase()));
    await tester.pump();
    expect(calls, greaterThan(before));
  });

  testWidgets('shows the empty state', (tester) async {
    await tester.pumpWidget(
      _app(
        (_) async => MainPageSlide(
          page: 1,
          name: 'IDOL 1',
          blocks: const [],
          next: const MainPageAdjacentSlide(page: 2, name: 'IDOL 2'),
          previous: const MainPageAdjacentSlide(page: 5, name: '6'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppText.emptySample), findsOneWidget);
  });

  testWidgets('warms the previous slide, then the next one', (tester) async {
    final page = MainPageSlide.fromJson(
      jsonDecode(File('test/fixtures/main_page.json').readAsStringSync())
          as Map<String, Object?>,
    );
    final requested = <int>[];
    await tester.pumpWidget(
      _app((number) async {
        requested.add(number);
        return page;
      }),
    );
    await tester.pump();
    expect(requested, [1, page.previous.page, page.next.page]);
  });

  testWidgets('shows the saved page and a 44 px menu target', (tester) async {
    final page = MainPageSlide.fromJson(
      jsonDecode(File('test/fixtures/main_page.json').readAsStringSync())
          as Map<String, Object?>,
    );
    await tester.pumpWidget(_app((_) async => page));
    await tester.pump();
    expect(find.byKey(const ValueKey('home-next')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-prev')), findsOneWidget);
    expect(find.text(AppText.women.toUpperCase()), findsOneWidget);
    expect(
      tester
          .getSize(find.widgetWithText(TextButton, AppText.women.toUpperCase()))
          .height,
      greaterThanOrEqualTo(44),
    );
    final logo = find.byKey(const ValueKey('home-logo'));
    final logoTop = tester.getTopLeft(logo).dy;
    await tester.scrollUntilVisible(find.text('НОВАЯ КОЛЛЕКЦИЯ'), 500);
    expect(find.text('НОВАЯ КОЛЛЕКЦИЯ'), findsOneWidget);
    expect(tester.getTopLeft(logo).dy, logoTop);
  });

  testWidgets('next arrow loads the following slide', (tester) async {
    final raw = jsonDecode(
      File('test/fixtures/main_page.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final first = MainPageSlide.fromJson(raw);
    final secondRaw = jsonDecode(jsonEncode(raw)) as Map<String, Object?>;
    secondRaw['next'] = {'page': 3, 'name': 'Дальше'};
    secondRaw['previous'] = {'page': 1, 'name': 'Назад'};
    final blocks = secondRaw['blocks']! as List<Object?>;
    final collection = blocks.last as Map<String, Object?>;
    collection['title'] = 'Второй слайд';
    final second = MainPageSlide.fromJson(secondRaw);
    await tester.pumpWidget(_app((page) async => page == 1 ? first : second));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('home-next')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: homeSlideMs + 50));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('ВТОРОЙ СЛАЙД'), 400);
    expect(find.text('ВТОРОЙ СЛАЙД'), findsOneWidget);
    expect(find.text('НОВАЯ КОЛЛЕКЦИЯ'), findsNothing);
  });

  testWidgets('swipe on the first banner loads the following slide', (
    tester,
  ) async {
    final raw = jsonDecode(
      File('test/fixtures/main_page.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final first = MainPageSlide.fromJson(raw);
    final secondRaw = jsonDecode(jsonEncode(raw)) as Map<String, Object?>;
    secondRaw['next'] = {'page': 3, 'name': 'Дальше'};
    secondRaw['previous'] = {'page': 1, 'name': 'Назад'};
    final blocks = secondRaw['blocks']! as List<Object?>;
    final collection = blocks.last as Map<String, Object?>;
    collection['title'] = 'Второй слайд';
    final second = MainPageSlide.fromJson(secondRaw);
    await tester.pumpWidget(_app((page) async => page == 1 ? first : second));
    await tester.pump();
    await tester.dragFrom(const Offset(400, 320), const Offset(0, -240));
    await tester.pump();
    expect(
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
      greaterThan(80),
    );
    // The banner is taller than the test surface, so the fling starts on the
    // visible part of it, under the header.
    await tester.flingFrom(const Offset(400, 320), const Offset(-320, 0), 2000);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: homeSlideMs + 50));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('ВТОРОЙ СЛАЙД'), 400);
    expect(find.text('ВТОРОЙ СЛАЙД'), findsOneWidget);
    expect(find.text('НОВАЯ КОЛЛЕКЦИЯ'), findsNothing);
  });
}

Widget _app(Future<MainPageSlide> Function(int page) load) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/catalog', builder: (context, state) => const SizedBox()),
      GoRoute(path: '/menu', builder: (context, state) => const SizedBox()),
      GoRoute(
        path: '/product/:code',
        builder: (context, state) => const SizedBox(),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      smallBasketProvider.overrideWith(_StillBasket.new),
      homeLoaderProvider.overrideWithValue(load),
    ],
    child: MaterialApp.router(theme: ThemeData(), routerConfig: router),
  );
}

class _StillBasket extends SmallBasketController {
  @override
  Future<SmallBasket> build() async => const SmallBasket();
}
