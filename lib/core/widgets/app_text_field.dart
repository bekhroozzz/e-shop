import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Underline field from the UIKIT input. The label sits on the top edge,
/// so a filled field stays the same height as an empty one.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.error,
    this.controller,
  });

  final String? label;
  final String? hint;
  final String? error;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final invalid = error != null;
    final textColor = invalid ? AppColors.error : AppColors.textPrimary;
    final line = UnderlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.none),
      borderSide: BorderSide(
        color: invalid ? AppColors.error : AppColors.controlSecondary,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            TextField(
              controller: controller,
              style: AppTextStyles.textS.copyWith(color: textColor),
              cursorColor: AppColors.textPrimary,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.textS.copyWith(
                  color: AppColors.textPrimaryDisabled,
                ),
                errorText: error,
                errorStyle: AppTextStyles.textS.copyWith(
                  color: AppColors.error,
                ),
                filled: true,
                fillColor: invalid
                    ? AppColors.backgroundError
                    : AppColors.backgroundBase,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s12,
                ),
                border: line,
                enabledBorder: line,
                focusedBorder: line,
                errorBorder: line,
                focusedErrorBorder: line,
                isDense: true,
              ),
            ),
            if (label != null)
              Positioned(
                top: 0,
                left: AppSpacing.s8,
                right: AppSpacing.s8,
                child: IgnorePointer(
                  child: Text(
                    label!.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
