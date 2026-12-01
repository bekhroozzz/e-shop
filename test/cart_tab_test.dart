import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/core/widgets/app_tab_bar.dart';
import 'package:idol/features/cart/basket.dart';
import 'package:idol/features/cart/basket_controller.dart';
import 'package:idol/features/cart/cart_screen.dart';
import 'package:idol/features/cart/wishlist_controller.dart';
import 'package:idol/features/catalog/catalog_controller.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('leaving the navbar branch restores its own tab', (tester) async {
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      _app(
        ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (context, visible, child) =>
              TickerMode(enabled: visible, child: child!),
          child: const CartScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('ВИШЛИСТ'));
    await tester.pumpAndSettle();
    expect(_selected(tester, 'ВИШЛИСТ'), isTrue);

    shown.value = false;
    await tester.pump();
    shown.value = true;
    await tester.pump();

    expect(_selected(tester, 'КОРЗИНА'), isTrue);
  });

  testWidgets('tapping the open navbar branch restores its own tab', (
    tester,
  ) async {
    late ProviderContainer container;
    await tester.pumpWidget(
      _app(
        const CartScreen(wishlist: true),
        container: (value) => container = value,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('КОРЗИНА'));
    await tester.pumpAndSettle();
    expect(_selected(tester, 'КОРЗИНА'), isTrue);

    container.read(shellReselectProvider.notifier).ping();
    await tester.pump();

    expect(_selected(tester, 'ВИШЛИСТ'), isTrue);
  });

  testWidgets('opening the cart loads once, returning loads again', (
    tester,
  ) async {
    final loads = <int>[0];
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      _app(
        ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (context, visible, child) =>
              TickerMode(enabled: visible, child: child!),
          child: const CartScreen(),
        ),
        basket: () => _CountingBasket(loads),
      ),
    );
    await tester.pumpAndSettle();
    expect(loads.single, 1);

    shown.value = false;
    await tester.pump();
    shown.value = true;
    await tester.pumpAndSettle();
    expect(loads.single, 2);
  });

  testWidgets('the wishlist route does not load the full basket', (
    tester,
  ) async {
    final loads = <int>[0];
    await tester.pumpWidget(
      _app(
        const CartScreen(wishlist: true),
        basket: () => _CountingBasket(loads),
      ),
    );
    await tester.pumpAndSettle();
    expect(loads.single, 0);

    await tester.tap(find.text('КОРЗИНА'));
    await tester.pumpAndSettle();
    expect(loads.single, 1);
  });
}

bool _selected(WidgetTester tester, String label) {
  final box = tester.widget<DecoratedBox>(
    find
        .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
        .first,
  );
  final decoration = box.decoration as BoxDecoration;
  return decoration.border?.bottom.color == AppColors.controlPrimary;
}

Widget _app(
  Widget home, {
  void Function(ProviderContainer container)? container,
  BasketController Function()? basket,
}) {
  final scope = ProviderContainer(
    overrides: [
      basketProvider.overrideWith(basket ?? _EmptyBasket.new),
      favoriteIdsProvider.overrideWith(_EmptyFavorites.new),
      popularProvider.overrideWith((ref) async => const []),
    ],
  );
  addTearDown(scope.dispose);
  container?.call(scope);
  return UncontrolledProviderScope(
    container: scope,
    child: MaterialApp(theme: AppTheme.light, home: home),
  );
}

class _EmptyBasket extends BasketController {
  @override
  Future<BasketView> build() async => const BasketView(lines: [], sum: 0);

  @override
  Future<void> reload() async {}
}

class _CountingBasket extends BasketController {
  _CountingBasket(this.loads);

  final List<int> loads;

  @override
  Future<BasketView> build() async {
    loads[0]++;
    return const BasketView(lines: [], sum: 0);
  }

  @override
  Future<void> reload() async {
    loads[0]++;
  }
}

class _EmptyFavorites extends FavoriteController {
  @override
  Future<List<int>> build() async => const [];
}
