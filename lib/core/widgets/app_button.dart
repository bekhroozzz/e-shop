import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_loader.dart';

enum AppButtonView { primary, secondary, border }

/// Square UIKIT button, size L. Visual height is 40.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.view = AppButtonView.primary,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonView view;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final foreground = _foreground(disabled);
    return AbsorbPointer(
      absorbing: loading,
      child: TextButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => _background(states),
          ),
          foregroundColor: WidgetStateProperty.all(foreground),
          overlayColor: const WidgetStatePropertyAll(Color(0x00000000)),
          splashFactory: NoSplash.splashFactory,
          elevation: const WidgetStatePropertyAll(0),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: AppSpacing.s32,
              vertical: AppSpacing.s8,
            ),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.none),
              side: _border(disabled),
            ),
          ),
        ),
        child: loading
            ? AppLoader(size: 16, color: foreground)
            : Text(
                label.toUpperCase(),
                style: AppTextStyles.buttonL.copyWith(color: foreground),
              ),
      ),
    );
  }

  Color _background(Set<WidgetState> states) {
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    return switch (view) {
      AppButtonView.primary =>
        disabled
            ? AppColors.controlPrimaryDisabled
            : pressed
            ? AppColors.controlPrimaryHover
            : AppColors.controlPrimary,
      AppButtonView.secondary =>
        disabled
            ? AppColors.controlTertiaryDisabled
            : pressed
            ? AppColors.controlTertiaryHover
            : AppColors.controlTertiary,
      AppButtonView.border => AppColors.backgroundBase,
    };
  }

  Color _foreground(bool disabled) {
    return switch (view) {
      AppButtonView.primary =>
        disabled ? AppColors.textInversionHover : AppColors.textInversion,
      AppButtonView.secondary || AppButtonView.border =>
        disabled ? AppColors.textPrimaryDisabled : AppColors.textPrimary,
    };
  }

  BorderSide _border(bool disabled) {
    if (view != AppButtonView.border) return BorderSide.none;
    return BorderSide(
      color: disabled ? AppColors.controlBorder : AppColors.controlPrimary,
      strokeAlign: BorderSide.strokeAlignInside,
    );
  }
}
