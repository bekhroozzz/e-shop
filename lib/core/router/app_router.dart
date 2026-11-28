import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../web_pages.dart';
import '../../webview_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/app_tab_bar.dart';
import '../widgets/widget_catalog.dart';
import '../../features/catalog/catalog_query.dart';
import '../../features/catalog/catalog_screen.dart';
import '../../features/catalog/catalog_tree.dart';
import '../../features/catalog/filters_screen.dart';
import '../../features/catalog/search_screen.dart';
import '../../features/cart/basket_controller.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/product/product_screen.dart';

final appRouter = GoRouter(
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/catalog',
              builder: (context, state) => const CatalogTreeScreen(),
              routes: [
                GoRoute(
                  path: 'search',
                  builder: (context, state) => const SearchScreen(),
                ),
                GoRoute(
                  path: 'list',
                  builder: (context, state) {
                    final query = state.uri.queryParameters['q'];
                    final path = state.uri.queryParameters['path'];
                    final scope = query != null
                        ? 'q:$query'
                        : (path ?? womenDressesPath);
                    return CatalogScreen(
                      scope: scope,
                      showBack: true,
                      showSearch: query != null,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/cart',
              builder: (context, state) => const CartScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) => const CartScreen(wishlist: true),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const _ProfileStub(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(path: '/search', redirect: (context, state) => '/catalog/search'),
    GoRoute(
      path: '/menu',
      builder: (context, state) => const _Stub(AppText.menu),
    ),
    GoRoute(
      path: '/stories',
      builder: (context, state) => const _Stub(AppText.stories),
    ),
    GoRoute(
      path: '/filters',
      builder: (context, state) => FiltersScreen(
        scope: state.uri.queryParameters['scope'] ?? womenDressesPath,
      ),
    ),
    GoRoute(
      path: '/quick-add',
      builder: (context, state) => const _Stub(AppText.quickAdd),
    ),
    GoRoute(
      path: '/sizes',
      builder: (context, state) => const _Stub(AppText.sizeTable),
    ),
    GoRoute(
      path: '/unavailable',
      builder: (context, state) => const _Stub(AppText.sizeUnavailable),
    ),
    GoRoute(
      path: '/product/:code',
      builder: (context, state) =>
          ProductScreen(code: state.pathParameters['code']!),
      routes: [
        GoRoute(
          path: 'reviews',
          builder: (context, state) => const _Stub(AppText.reviews),
        ),
      ],
    ),
    GoRoute(
      path: '/checkout',
      builder: (context, state) => const _Stub(AppText.checkout),
      routes: [
        GoRoute(
          path: 'payment',
          builder: (context, state) => const _Stub(AppText.payment),
        ),
      ],
    ),
    GoRoute(
      path: '/orders',
      builder: (context, state) => const _Stub(AppText.orders),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) => const _Stub(AppText.order),
          routes: [
            GoRoute(
              path: 'return',
              builder: (context, state) => const _Stub(AppText.orderReturn),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/auth',
      builder: (context, state) => const _Stub(AppText.auth),
    ),
    GoRoute(
      path: '/personal',
      builder: (context, state) => const _Stub(AppText.personalData),
    ),
    GoRoute(
      path: '/loyalty',
      builder: (context, state) => const _Stub(AppText.loyalty),
    ),
    GoRoute(
      path: '/card',
      builder: (context, state) => const _Stub(AppText.myCard),
    ),
    GoRoute(
      path: '/mailing',
      builder: (context, state) => const _Stub(AppText.mailing),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const _Stub(AppText.notifications),
    ),
    GoRoute(
      path: '/push',
      builder: (context, state) => const _Stub(AppText.push),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const _Stub(AppText.settings),
    ),
    GoRoute(
      path: '/gift-card',
      builder: (context, state) => const _Stub(AppText.giftCard),
    ),
    GoRoute(
      path: '/fitting',
      builder: (context, state) => const _Stub(AppText.fitting),
    ),
    GoRoute(
      path: '/webview',
      builder: (context, state) => WebViewScreen(
        title: state.uri.queryParameters['title'] ?? '',
        path: state.uri.queryParameters['path'] ?? '/',
      ),
    ),
    GoRoute(
      path: '/dev/widgets',
      builder: (context, state) => const WidgetCatalog(),
    ),
  ],
);

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(basketCountProvider);
    return Scaffold(
      body: shell,
      extendBody: true,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
          child: AppTabBar(
            index: shell.currentIndex,
            cartCount: count,
            onTap: shell.goBranch,
          ),
        ),
      ),
    );
  }
}

class _Stub extends StatelessWidget {
  const _Stub(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Text(title, style: AppTextStyles.h1),
        ),
      ),
    );
  }
}

class _ProfileStub extends StatelessWidget {
  const _ProfileStub();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            const Text(AppText.profile, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.s16),
            for (final page in webPages)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(page.title, style: AppTextStyles.textM),
                onTap: () {
                  context.push(
                    Uri(
                      path: '/webview',
                      queryParameters: {'title': page.title, 'path': page.path},
                    ).toString(),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
