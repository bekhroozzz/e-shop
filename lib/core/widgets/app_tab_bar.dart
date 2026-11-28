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

class AppTabBar extends StatelessWidget {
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
          key: pillKey,
          width: AppSpacing.tabBarWidth,
          height: AppSpacing.tabBarHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
          decoration: BoxDecoration(
            color: AppColors.tabBar,
            borderRadius: BorderRadius.circular(AppRadius.tabBar),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    label: _items[i].$1,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(i),
                      child: Center(
                        child: Container(
                          width: AppSpacing.tabBarHeight,
                          height: AppSpacing.tabBarHeight,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i == index ? AppColors.tabSelected : null,
                            shape: BoxShape.circle,
                            border: i == index
                                ? Border.all(color: AppColors.tabSelectedBorder)
                                : null,
                          ),
                          child: SizedBox(
                            width: AppSpacing.tabIcon,
                            height: AppSpacing.tabIcon,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SvgPicture.asset(
                                  _items[i].$2,
                                  colorFilter: ColorFilter.mode(
                                    i == index
                                        ? AppColors.textPrimary
                                        : AppColors.textInversion,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                if (i == 2 && cartCount > 0)
                                  Positioned(
                                    left: 5,
                                    right: 5,
                                    top: 9,
                                    bottom: 6,
                                    child: Center(
                                      child: Text(
                                        '$cartCount',
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontFamily: AppTextStyles.family,
                                          fontSize: 7,
                                          height: 8 / 7,
                                          fontVariations: const [
                                            FontVariation.weight(600),
                                          ],
                                          color: i == index
                                              ? AppColors.textPrimary
                                              : AppColors.textInversion,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
