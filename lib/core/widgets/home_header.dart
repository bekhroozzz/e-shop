import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../web_pages.dart';
import '../theme/app_theme.dart';
import 'photo_ink.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.onLocation,
    required this.onWomen,
    required this.onMen,
    required this.onLookbooks,
    this.ink = AppColors.textInversion,
  });

  final VoidCallback onLocation;
  final VoidCallback onWomen;
  final VoidCallback onMen;
  final VoidCallback onLookbooks;

  /// Black on a light hero, white on a dark one.
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: AppSpacing.navBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _Hit(
                onPressed: onLocation,
                child: SvgPicture.asset(
                  'assets/icons/pin.svg',
                  colorFilter: photoInkFilter(ink),
                ),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _MenuLink(label: AppText.women, onPressed: onWomen, ink: ink),
            const SizedBox(width: AppSpacing.menuGap),
            _MenuLink(label: AppText.men, onPressed: onMen, ink: ink),
            const SizedBox(width: AppSpacing.menuGap),
            _MenuLink(
              label: AppText.lookbooks,
              onPressed: onLookbooks,
              ink: ink,
            ),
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
  const _MenuLink({
    required this.label,
    required this.onPressed,
    required this.ink,
  });

  final String label;
  final VoidCallback onPressed;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: ink,
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.textS.copyWith(color: ink),
      ),
    );
  }
}
