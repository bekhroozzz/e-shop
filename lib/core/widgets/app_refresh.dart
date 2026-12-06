import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/cart/basket_controller.dart';
import '../../features/cart/wishlist_controller.dart';
import '../api/api_client.dart';
import '../theme/app_theme.dart';

/// Lets a short page still pull down.
const appRefreshPhysics = AlwaysScrollableScrollPhysics();

/// Pull-to-refresh spinner. The child has to be a scroll view.
class AppRefresh extends StatelessWidget {
  const AppRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.controlPrimary,
      backgroundColor: AppColors.backgroundBase,
      onRefresh: onRefresh,
      child: child,
    );
  }
}

/// `GET /api/user/current`, `GET /api/basket/small`, and favorite ids.
/// An open cart or wishlist is reloaded too, because those tabs stay alive.
/// All calls start before the first await, because `ref` is not usable after
/// the widget is gone. The wishlist waits for the new ids on its own.
Future<void> refreshShared(WidgetRef ref) {
  return Future.wait([
    _quiet(ref.refresh(sessionUserProvider.future)),
    ref.read(smallBasketProvider.notifier).reload(),
    _quiet(ref.refresh(favoriteIdsProvider.future)),
    if (ref.read(wishlistProvider.exists))
      _quiet(ref.refresh(wishlistProvider.future)),
  ]);
}

/// Page data and the shared calls together. A failed call keeps the last data.
Future<void> refreshPage(WidgetRef ref, Future<void> Function() reload) {
  return Future.wait([refreshShared(ref), _quiet(reload())]);
}

Future<void> _quiet(Future<void> future) async {
  try {
    await future;
  } on Exception {
    // The spinner ends. The page keeps what it already showed.
  }
}
