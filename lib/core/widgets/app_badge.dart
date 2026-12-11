import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Product label. The kit draws this as text, without a fill.
class AppBadge extends StatelessWidget {
  const AppBadge(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = color == null
        ? AppTextStyles.cardLabel
        : AppTextStyles.cardLabel.copyWith(color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: Text(label.toUpperCase(), style: style),
    );
  }
}
