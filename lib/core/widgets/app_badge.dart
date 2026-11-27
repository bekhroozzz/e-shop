import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Product label. The kit draws this as text, without a fill.
class AppBadge extends StatelessWidget {
  const AppBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: Text(label.toUpperCase(), style: AppTextStyles.cardLabel),
    );
  }
}
