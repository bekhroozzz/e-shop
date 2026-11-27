import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../web_pages.dart';
import '../theme/app_theme.dart';

class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (AppText.home, 'assets/icons/tab_home.svg'),
    (AppText.catalog, 'assets/icons/tab_catalog.svg'),
    (AppText.cart, 'assets/icons/tab_cart.svg'),
    (AppText.favorites, 'assets/icons/tab_favorites.svg'),
    (AppText.profile, 'assets/icons/tab_profile.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1,
      child: Container(
        width: AppSpacing.tabBarWidth,
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.tabBar,
          borderRadius: BorderRadius.circular(AppRadius.tabBar),
        ),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == index,
                  label: _items[i].$1,
                  child: GestureDetector(
                    onTap: () => onTap(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s8,
                      ),
                      decoration: i == index
                          ? BoxDecoration(
                              color: AppColors.tabSelected,
                              borderRadius: BorderRadius.circular(
                                AppRadius.tabItem,
                              ),
                              border: Border.all(
                                color: AppColors.tabSelectedBorder,
                              ),
                            )
                          : null,
                      child: SvgPicture.asset(_items[i].$2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
