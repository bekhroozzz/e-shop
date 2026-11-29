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
    this.small = false,
    this.expand = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonView view;
  final bool loading;
  final bool small;
  final bool expand;
  final Widget? icon;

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
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: small ? AppSpacing.s24 : AppSpacing.s32,
              vertical: small ? AppSpacing.s12 : AppSpacing.s8,
            ),
          ),
          minimumSize: WidgetStatePropertyAll(
            Size(expand ? double.infinity : 0, 40),
          ),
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
            : _label(foreground),
      ),
    );
  }

  Widget _label(Color foreground) {
    final text = Text(
      label.toUpperCase(),
      style: (small ? AppTextStyles.buttonS : AppTextStyles.buttonL).copyWith(
        color: foreground,
      ),
    );
    final mark = icon;
    if (mark == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
          child: SizedBox.square(dimension: AppSpacing.s12, child: mark),
        ),
        const SizedBox(width: AppSpacing.s8),
        text,
      ],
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
