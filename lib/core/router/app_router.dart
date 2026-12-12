import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPage;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../web_pages.dart';
import '../../webview_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/app_tab_bar.dart';
import '../widgets/app_tooltip.dart';
import '../widgets/widget_catalog.dart';
import '../../features/catalog/catalog_query.dart';
import '../../features/catalog/catalog_screen.dart';
import '../../features/catalog/catalog_tree.dart';
import '../../features/catalog/filters_screen.dart';
import '../../features/catalog/search_screen.dart';
import '../../features/cart/basket_controller.dart';
import '../../features/cart/wishlist_controller.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/checkout/order_final_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/product/product_screen.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/profile/mailing_screen.dart';
import '../../features/profile/order_detail_screen.dart';
import '../../features/profile/orders_screen.dart';
import '../../features/profile/personal_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/splash/splash_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/splash',
  redirect: (context, state) => splashRedirect(state.uri),
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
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
                  pageBuilder: (context, state) {
                    final query = state.uri.queryParameters['q'];
                    final path = state.uri.queryParameters['path'];
                    final scope = query != null
                        ? 'q:$query'
                        : (path ?? womenDressesPath);
                    return CupertinoPage<void>(
                      key: state.pageKey,
                      child: CatalogScreen(
                        scope: scope,
                        showBack: true,
                        showSearch: query != null,
                      ),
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
              routes: [
                GoRoute(
                  path: 'final/:orderId',
                  parentNavigatorKey: _rootKey,
                  builder: (context, state) => OrderFinalScreen(
                    orderId: state.pathParameters['orderId']!,
                  ),
                ),
              ],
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
              builder: (context, state) => const ProfileScreen(),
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
      builder: (context, state) => const CheckoutScreen(),
      routes: [
        GoRoute(
          path: 'payment',
          builder: (context, state) => const _Stub(AppText.payment),
        ),
      ],
    ),
    GoRoute(
      path: '/orders',
      builder: (context, state) => const OrdersScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) => OrderDetailScreen(
            id: state.pathParameters['id']!,
            orderId: state.uri.queryParameters['orderId'],
          ),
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
      builder: (context, state) {
        final road = state.uri.queryParameters['road'];
        return AuthScreen(fromCart: road == 'cart' || road == 'basket');
      },
    ),
    GoRoute(
      path: '/personal',
      builder: (context, state) => const PersonalScreen(),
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
      builder: (context, state) => const MailingScreen(),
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
        short: state.uri.queryParameters['short'] != 'false',
      ),
    ),
    if (kDebugMode)
      GoRoute(
        path: '/dev/widgets',
        builder: (context, state) => const WidgetCatalog(),
      ),
  ],
);

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _onScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final chrome = ref.read(chromeHiddenProvider.notifier);
    if (notification.direction == ScrollDirection.reverse) chrome.hide(true);
    if (notification.direction == ScrollDirection.forward) chrome.hide(false);
    return false;
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shell.currentIndex != widget.shell.currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(chromeHiddenProvider.notifier).hide(false);
        ref.read(shellReselectProvider.notifier).ping();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(basketCountProvider);
    final hint = ref.watch(cartHintProvider);
    final hidden = ref.watch(chromeHiddenProvider);
    ref.watch(favoriteIdsProvider);
    final shell = widget.shell;
    final safe = MediaQuery.paddingOf(context).bottom;
    final tabBottom = safe > 0 ? safe : AppSpacing.tabBarBottom;
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          NotificationListener<UserScrollNotification>(
            onNotification: _onScroll,
            child: shell,
          ),
          if (hint != null && !hidden)
            Positioned(
              left: 0,
              right: 0,
              bottom: tabBottom + AppSpacing.tabBarHeight + AppSpacing.s8,
              child: IgnorePointer(
                child: Center(
                  child: AppTooltip(
                    key: const Key('navbar-cart-tip'),
                    message: hint,
                    tail: TooltipTail.down,
                    align: TooltipAlign.center,
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              ignoring: hidden,
              child: AnimatedSlide(
                offset: hidden ? const Offset(0, 1.4) : Offset.zero,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                child: AppTabBar(
                  index: shell.currentIndex,
                  cartCount: count,
                  onTap: (index) {
                    final same = index == shell.currentIndex;
                    shell.goBranch(index);
                    if (same) ref.read(shellReselectProvider.notifier).ping();
                  },
                ),
              ),
            ),
          ),
        ],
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
