import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SheetPage extends StatelessWidget {
  const SheetPage({super.key, required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          SizedBox(height: MediaQuery.paddingOf(context).top),
          SizedBox(
            height: AppSpacing.navBarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: AppTextStyles.textM.copyWith(
                      fontVariations: const [FontVariation.weight(500)],
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 24),
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
