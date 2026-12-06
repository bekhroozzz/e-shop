import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Grey (or [error]) box with an "i" mark and a message.
class AppNotice extends StatelessWidget {
  const AppNotice({
    super.key,
    required this.child,
    this.error = false,
    this.inset = false,
    this.align = CrossAxisAlignment.center,
  });

  final Widget child;
  final bool error;

  /// 16 instead of 20 on the sides.
  final bool inset;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: error ? AppColors.backgroundError : AppColors.backgroundSecondary,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: inset ? AppSpacing.s16 : AppSpacing.s20,
          vertical: AppSpacing.s16,
        ),
        child: Row(
          crossAxisAlignment: align,
          children: [
            Container(
              width: AppSpacing.s24,
              height: AppSpacing.s24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.textPrimary),
              ),
              child: const Text('i', style: AppTextStyles.textM),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
