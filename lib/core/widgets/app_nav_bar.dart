import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Back arrow on the left, centered title.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(title.toUpperCase(), style: AppTextStyles.h2),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              padding: const EdgeInsets.all(AppSpacing.s8),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              icon: SvgPicture.asset(
                'assets/icons/auth_back.svg',
                width: 24,
                height: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
