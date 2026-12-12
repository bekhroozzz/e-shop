import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../web_pages.dart';
import '../product/stock_subscribe.dart';

class SizeOption {
  const SizeOption({
    required this.id,
    required this.name,
    required this.available,
    required this.note,
  });

  final int? id;
  final String name;
  final bool available;
  final String note;
}

/// Returns the offer id. The redesign adds that offer as soon as a size is chosen.
Future<int?> showSizeSheet(
  BuildContext context,
  List<SizeOption> sizes, {
  VoidCallback? onChart,
}) {
  return showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    backgroundColor: AppColors.backgroundBase,
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    builder: (context) => _SizeSheet(sizes: sizes, onChart: onChart),
  );
}

class _SizeSheet extends StatelessWidget {
  const _SizeSheet({required this.sizes, required this.onChart});

  final List<SizeOption> sizes;
  final VoidCallback? onChart;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.backgroundBase,
        boxShadow: AppShadows.top,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(color: AppColors.controlBorder),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s40,
                    vertical: AppSpacing.s24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppText.chooseSize.toUpperCase(),
                        style: AppTextStyles.buttonS.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      for (final size in sizes) _SizeRow(size: size),
                    ],
                  ),
                ),
              ),
              if (onChart != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.s40,
                    AppSpacing.s24,
                    AppSpacing.s40,
                    AppSpacing.s40 + bottom,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onChart,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.textPrimary,
                      ),
                      child: Text(
                        AppText.sizeTable.toUpperCase(),
                        style: AppTextStyles.textS,
                      ),
                    ),
                  ),
                )
              else
                SizedBox(height: bottom),
            ],
          ),
        ),
      ),
    );
  }
}

class _SizeRow extends StatelessWidget {
  const _SizeRow({required this.size});

  final SizeOption size;

  @override
  Widget build(BuildContext context) {
    final last = size.note.toLowerCase() == AppText.lastPiece.toLowerCase();
    final note = !size.available
        ? AppText.notifyArrival
        : (last || size.note.isEmpty ? '' : size.note);
    final id = size.id;
    return InkWell(
      onTap: id == null
          ? null
          : size.available
          ? () => Navigator.pop(context, id)
          : () =>
                showStockSubscribe(context, productId: id, sizeName: size.name),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Text(size.name.toUpperCase(), style: AppTextStyles.textS),
            if (last) ...[
              const SizedBox(width: AppSpacing.s4),
              const _LastBadge(),
            ],
            const Spacer(),
            if (note.isNotEmpty)
              Text(
                note.toUpperCase(),
                style: AppTextStyles.caption.copyWith(
                  fontVariations: const [FontVariation.weight(500)],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LastBadge extends StatelessWidget {
  const _LastBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s2,
        ),
        child: Text(
          AppText.lastPiece.toUpperCase(),
          style: AppTextStyles.caption.copyWith(
            fontVariations: const [FontVariation.weight(500)],
          ),
        ),
      ),
    );
  }
}
