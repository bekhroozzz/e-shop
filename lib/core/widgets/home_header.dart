import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../web_pages.dart';
import '../theme/app_theme.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.onLocation,
    required this.onWomen,
    required this.onMen,
    required this.onLookbooks,
  });

  final VoidCallback onLocation;
  final VoidCallback onWomen;
  final VoidCallback onMen;
  final VoidCallback onLookbooks;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: AppSpacing.navBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _Hit(
                    onPressed: onLocation,
                    child: SvgPicture.asset('assets/icons/pin.svg'),
                  ),
                ),
                SvgPicture.asset('assets/icons/logo.svg'),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _MenuLink(label: AppText.women, onPressed: onWomen),
            const SizedBox(width: AppSpacing.menuGap),
            _MenuLink(label: AppText.men, onPressed: onMen),
            const SizedBox(width: AppSpacing.menuGap),
            _MenuLink(label: AppText.lookbooks, onPressed: onLookbooks),
          ],
        ),
      ],
    );
  }
}

class _Hit extends StatelessWidget {
  const _Hit({required this.onPressed, required this.child});

  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: child,
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _MenuLink extends StatelessWidget {
  const _MenuLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: AppColors.textInversion,
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.textS.copyWith(color: AppColors.textInversion),
      ),
    );
  }
}
