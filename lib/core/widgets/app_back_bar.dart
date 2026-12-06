import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Page bar that sits under the status bar: plain back arrow, optional title.
class AppBackBar extends StatelessWidget {
  const AppBackBar({super.key, required this.onBack, this.title});

  final VoidCallback onBack;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final label = title;
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: SizedBox(
          height: AppSpacing.navBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: onBack,
                    behavior: HitTestBehavior.opaque,
                    child: SvgPicture.asset(
                      'assets/icons/product_back.svg',
                      width: AppSpacing.s24,
                      height: AppSpacing.s24,
                    ),
                  ),
                ),
                if (label != null)
                  Text(
                    label.toUpperCase(),
                    style: AppTextStyles.textM.copyWith(
                      fontVariations: const [FontVariation.weight(500)],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
