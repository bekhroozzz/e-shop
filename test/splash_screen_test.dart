import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idol/core/api/generated/pages/models/main_page_adjacent_slide.dart';
import 'package:idol/core/api/generated/pages/models/main_page_slide.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/home/presentation/home_controller.dart';
import 'package:idol/features/splash/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a normal launch is sent to the splash, then released', () {
    splashSeen = false;
    splashAfter = null;
    expect(splashRedirect(Uri.parse('/')), '/splash');
    expect(splashAfter, '/');
    expect(splashRedirect(Uri.parse('/splash')), isNull);
    expect(splashAfter, '/');
    splashSeen = true;
    expect(splashRedirect(Uri.parse('/product/coat')), isNull);
    splashSeen = false;
    splashAfter = null;
  });

  testWidgets('splash stays up until the home page has loaded', (tester) async {
    splashSeen = false;
    splashAfter = null;
    final gate = Completer<MainPageSlide>();
    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const ColoredBox(
            color: AppColors.backgroundBase,
            child: Text('home'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [homeLoaderProvider.overrideWithValue((_) => gate.future)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();

    final logo = find.byKey(const Key('splash-logo'));
    expect(logo, findsOneWidget);
    final screen = tester.getRect(find.byType(SplashScreen));
    final mark = tester.getRect(logo);
    expect(mark.center.dx, closeTo(screen.center.dx, 0.5));
    expect(mark.center.dy, closeTo(screen.center.dy, 0.5));
    expect(mark.width / mark.height, closeTo(1 / splashLogoAspect, 0.02));
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byType(SplashScreen),
              matching: find.byType(ColoredBox),
            ),
          )
          .color,
      AppColors.textPrimary,
    );

    expect(find.text('home'), findsNothing);

    gate.complete(
      const MainPageSlide(
        page: 1,
        name: 'home',
        next: MainPageAdjacentSlide(page: 2, name: ''),
        previous: MainPageAdjacentSlide(page: 0, name: ''),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('splash leaves after 5 seconds if home is still loading', (
    tester,
  ) async {
    splashSeen = false;
    splashAfter = null;
    final gate = Completer<MainPageSlide>();
    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const ColoredBox(
            color: AppColors.backgroundBase,
            child: Text('home'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [homeLoaderProvider.overrideWithValue((_) => gate.future)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('splash-logo')), findsOneWidget);

    await tester.pump(splashTimeout);
    await tester.pump();
    expect(find.text('home'), findsOneWidget);
  });
}
