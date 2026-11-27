import 'package:material_ui/material_ui.dart';

import '../../web_pages.dart';
import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_button.dart';
import 'app_empty_state.dart';
import 'app_error_state.dart';
import 'app_loader.dart';
import 'app_text_field.dart';
import 'product_card.dart';

class WidgetCatalog extends StatelessWidget {
  const WidgetCatalog({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            Text(AppText.widgetCatalog, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.s24),
            AppButton(label: AppText.buttonSample, onPressed: _noop),
            const SizedBox(height: AppSpacing.s8),
            AppButton(
              label: AppText.buttonSample,
              onPressed: _noop,
              view: AppButtonView.secondary,
            ),
            const SizedBox(height: AppSpacing.s8),
            AppButton(
              label: AppText.buttonSample,
              onPressed: _noop,
              view: AppButtonView.border,
            ),
            const SizedBox(height: AppSpacing.s8),
            const AppButton(label: AppText.buttonSample, onPressed: null),
            const SizedBox(height: AppSpacing.s8),
            AppButton(
              label: AppText.buttonSample,
              onPressed: _noop,
              loading: true,
            ),
            const SizedBox(height: AppSpacing.s24),
            const AppTextField(
              label: AppText.fieldLabel,
              hint: AppText.fieldHint,
            ),
            const SizedBox(height: AppSpacing.s16),
            const AppTextField(
              label: AppText.fieldLabel,
              hint: AppText.fieldHint,
              error: AppText.fieldError,
            ),
            const SizedBox(height: AppSpacing.s24),
            const SizedBox(
              width: 194,
              child: ProductCard(
                name: AppText.productName,
                price: AppText.productPrice,
                oldPrice: AppText.productOldPrice,
                badges: [AppText.badgeNew, AppText.badgeSale],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            const AppBadge(AppText.badgeNew),
            const SizedBox(height: AppSpacing.s16),
            const AppLoader(),
            const SizedBox(height: AppSpacing.s16),
            const SizedBox(
              height: 80,
              child: AppEmptyState(message: AppText.emptySample),
            ),
            SizedBox(
              height: 120,
              child: AppErrorState(
                message: AppText.networkError,
                onRetry: _noop,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _noop() {}
