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
import 'package:idol/features/home/presentation/home_controller.dart';
import 'package:idol/features/home/presentation/home_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('formats prices with a thousands gap', () {
    expect(formatRubles(8990), '8 990 ₽');
    expect(formatRubles(1000), '1 000 ₽');
  });

  testWidgets('shows a loader', (tester) async {
    await tester.pumpWidget(_app(() => Completer<MainPageSlide>().future));
    expect(find.byType(AppLoader), findsOneWidget);
  });

  testWidgets('shows an error and retries', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _app(() async {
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
        () async => MainPageSlide(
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

  testWidgets('shows the saved page and a 44 px menu target', (tester) async {
    final page = MainPageSlide.fromJson(
      jsonDecode(File('test/fixtures/main_page.json').readAsStringSync())
          as Map<String, Object?>,
    );
    await tester.pumpWidget(_app(() async => page));
    await tester.pump();
    expect(find.text(AppText.women.toUpperCase()), findsOneWidget);
    expect(
      tester
          .getSize(find.widgetWithText(TextButton, AppText.women.toUpperCase()))
          .height,
      greaterThanOrEqualTo(44),
    );
    await tester.scrollUntilVisible(find.text('Новая коллекция'), 500);
    expect(find.text('Новая коллекция'), findsOneWidget);
  });
}

Widget _app(Future<MainPageSlide> Function() load) {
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
    overrides: [homeLoaderProvider.overrideWithValue(load)],
    child: MaterialApp.router(theme: ThemeData(), routerConfig: router),
  );
}
