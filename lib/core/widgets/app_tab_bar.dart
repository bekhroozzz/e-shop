import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../web_pages.dart';
import '../theme/app_theme.dart';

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
    final bottom = safe > AppSpacing.tabBarBottom
        ? safe
        : AppSpacing.tabBarBottom;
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s4,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: i == index ? AppColors.tabSelected : null,
                            borderRadius: BorderRadius.circular(
                              AppRadius.tabItem,
                            ),
                            border: i == index
                                ? Border.all(color: AppColors.tabSelectedBorder)
                                : null,
                          ),
                          child: Center(
                            child: SizedBox(
                              width: AppSpacing.tabIcon,
                              height: AppSpacing.tabIcon,
                              child: Center(
                                // Loose constraints: a tight width scales the SVG up to the cell.
                                child: Stack(
                                  clipBehavior: Clip.none,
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
                                        right: -8,
                                        top: -6,
                                        child: Text(
                                          '$cartCount',
                                          style: AppTextStyles.caption.copyWith(
                                            color: i == index
                                                ? AppColors.textPrimary
                                                : AppColors.textInversion,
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
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
