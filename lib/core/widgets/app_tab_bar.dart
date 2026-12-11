import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../web_pages.dart';
import '../theme/app_theme.dart';

/// Bottom pill and the cart tabs share one scroll direction.
class ChromeHidden extends Notifier<bool> {
  @override
  bool build() => false;

  void hide(bool hidden) {
    if (state == hidden) return;
    state = hidden;
  }
}

final chromeHiddenProvider = NotifierProvider<ChromeHidden, bool>(
  ChromeHidden.new,
);

/// Bumped when a navbar branch is shown again. Cart and wishlist stay
/// mounted, so they listen and reopen the tab that belongs to the branch.
class ShellReselect extends Notifier<int> {
  @override
  int build() => 0;

  void ping() => state++;
}

final shellReselectProvider = NotifierProvider<ShellReselect, int>(
  ShellReselect.new,
);

class AppTabBar extends StatefulWidget {
  const AppTabBar({
    super.key,
    required this.index,
    required this.onTap,
    this.cartCount = 0,
  });

  final int index;
  final ValueChanged<int> onTap;
  final int cartCount;

  static const pillKey = Key('tab-bar-pill');
  static const indicatorKey = Key('tab-bar-indicator');

  @override
  State<AppTabBar> createState() => _AppTabBarState();
}

class _AppTabBarState extends State<AppTabBar>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 320);

  late final AnimationController _move;
  late double _from;
  late int _to;

  @override
  void initState() {
    super.initState();
    _from = widget.index.toDouble();
    _to = widget.index;
    _move = AnimationController(vsync: this, duration: _duration, value: 1);
  }

  @override
  void didUpdateWidget(AppTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _from = _position;
    _to = widget.index;
    _move.forward(from: 0);
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  double get _position {
    final t = Curves.easeInOutCubic.transform(_move.value);
    return _from + (_to - _from) * t;
  }

  static const _items = [
    (AppText.home, 'assets/icons/tab_home.svg'),
    (AppText.catalog, 'assets/icons/tab_catalog.svg'),
    (AppText.cart, 'assets/icons/tab_cart.svg'),
    (AppText.favorites, 'assets/icons/tab_favorites.svg'),
    (AppText.profile, 'assets/icons/tab_profile.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).bottom;
    // The reference pill sits on the system inset. 31 is only the
    // gap used when the device reports no inset.
    final bottom = safe > 0 ? safe : AppSpacing.tabBarBottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Center(
        heightFactor: 1,
        child: Container(
          key: AppTabBar.pillKey,
          width: AppSpacing.tabBarWidth,
          height: AppSpacing.tabBarHeight,
          decoration: BoxDecoration(
            color: AppColors.tabBar,
            borderRadius: BorderRadius.circular(AppRadius.tabBar),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return AnimatedBuilder(
                animation: _move,
                builder: (context, _) {
                  // 4px inset: radius 30 on the 40px slot clamps to 20,
                  // which sits inside the bar's radius 40 on 48px.
                  const inset = AppSpacing.s4;
                  final pos = _position;
                  final slot =
                      (constraints.maxWidth - inset * 2) / _items.length;
                  final active = pos.round().clamp(0, _items.length - 1);
                  return Stack(
                    children: [
                      Positioned(
                        key: AppTabBar.indicatorKey,
                        left: inset + slot * pos,
                        top: inset,
                        width: slot,
                        height: constraints.maxHeight - inset * 2,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.tabSelected,
                            borderRadius: BorderRadius.all(
                              Radius.circular(AppRadius.tabItem),
                            ),
                            border: Border.fromBorderSide(
                              BorderSide(color: AppColors.tabSelectedBorder),
                            ),
                          ),
                        ),
                      ),
                      for (var i = 0; i < _items.length; i++)
                        Positioned(
                          left: inset + slot * i,
                          top: 0,
                          width: slot,
                          height: constraints.maxHeight,
                          child: _tab(i, i == active),
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _tab(int index, bool selected) {
    final color = selected ? AppColors.textPrimary : AppColors.textInversion;
    return Semantics(
      button: true,
      selected: selected,
      label: _items[index].$1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTap(index),
        child: Center(
          child: SizedBox(
            width: AppSpacing.tabIcon,
            height: AppSpacing.tabIcon,
            child: index == 2
                ? CartMark(count: widget.cartCount, color: color)
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      SvgPicture.asset(
                        _items[index].$2,
                        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Bag from `tab_cart.svg` at its own 17×16 size, inside the 24px slot.
/// The count sits in the bag, same as the bottom navbar.
class CartMark extends StatelessWidget {
  const CartMark({super.key, required this.count, required this.color});

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.tabIcon,
      height: AppSpacing.tabIcon,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(
            'assets/icons/tab_cart.svg',
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          if (count > 0)
            Positioned(
              left: 5,
              right: 5,
              top: 9,
              bottom: 6,
              child: Center(
                child: Text(
                  '$count',
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: AppTextStyles.family,
                    fontSize: 7,
                    height: 8 / 7,
                    fontVariations: const [FontVariation.weight(600)],
                    color: color,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
