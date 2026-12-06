import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Without [onTap] it only draws the state and the parent handles the tap.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.on, this.onTap});

  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 30,
        height: AppSpacing.s16,
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: on ? AppColors.controlPrimary : AppColors.textSecondary,
          borderRadius: BorderRadius.circular(AppRadius.tabBar),
        ),
        child: Container(
          width: AppSpacing.s16,
          height: AppSpacing.s12,
          decoration: BoxDecoration(
            color: AppColors.backgroundBase,
            borderRadius: BorderRadius.circular(AppRadius.tabBar),
          ),
        ),
      ),
    );
  }
}
