import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Underline field from the UIKIT input. Label sits above the line.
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!.toUpperCase(), style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.s4),
        ],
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
            errorStyle: AppTextStyles.textS.copyWith(color: AppColors.error),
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
      ],
    );
  }
}
