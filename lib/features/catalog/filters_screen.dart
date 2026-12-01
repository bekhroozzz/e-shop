import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_refresh.dart';
import '../../core/widgets/app_button.dart';
import '../../web_pages.dart';
import 'catalog_controller.dart';
import 'catalog_query.dart';

class FiltersScreen extends ConsumerStatefulWidget {
  const FiltersScreen({super.key, required this.scope});

  final String scope;

  @override
  ConsumerState<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends ConsumerState<FiltersScreen> {
  final _expanded = <String>{};

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider(widget.scope));
    final view = catalog.value;
    if (view == null) {
      return const ColoredBox(
        color: AppColors.backgroundBase,
        child: SizedBox.expand(),
      );
    }
    final body = view.page.catalogBody;
    final sorts = readSort(body);
    final facets = readFacets(body);
    final total = catalogTotal(view.page) ?? view.products.length;
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: SizedBox(
              height: AppSpacing.navBarHeight,
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: view.selection.isNarrowed
                        ? TextButton(
                            onPressed: view.refreshing
                                ? null
                                : () => ref
                                      .read(
                                        catalogProvider(widget.scope).notifier,
                                      )
                                      .reset(),
                            child: Text(
                              AppText.reset.toUpperCase(),
                              style: AppTextStyles.buttonS,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Expanded(
                    child: Text(
                      AppText.filterTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h3,
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.close, size: AppSpacing.tabIcon),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AppRefresh(
              onRefresh: () => refreshPage(
                ref,
                () => ref.read(catalogProvider(widget.scope).notifier).reload(),
              ),
              child: ListView(
                physics: appRefreshPhysics,
                padding: const EdgeInsets.only(bottom: AppSpacing.s24),
                children: [
                  if (sorts.isNotEmpty)
                    _Section(
                      title: AppText.sort,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final option in sorts)
                            _Hit(
                              selected: option.selected,
                              label: option.name,
                              onTap: view.refreshing
                                  ? null
                                  : () => _apply(
                                      CatalogSelection(
                                        path: view.selection.path,
                                        sort: option.sort,
                                        order: option.order,
                                        filters: view.selection.filters,
                                        priceFrom: view.selection.priceFrom,
                                        priceTo: view.selection.priceTo,
                                        q: view.selection.q,
                                      ),
                                    ),
                            ),
                        ],
                      ),
                    ),
                  for (final facet in facets)
                    if (facet.type == 'range' &&
                        facet.min != null &&
                        facet.max != null)
                      _Price(scope: widget.scope, view: view, facet: facet)
                    else if (facet.items.isNotEmpty)
                      _Choices(
                        title: facet.name,
                        items: _visible(facet),
                        more:
                            facet.items.length > 8 &&
                            !_expanded.contains(facet.code),
                        onMore: () => setState(() => _expanded.add(facet.code)),
                        onTap: view.refreshing
                            ? null
                            : (value) => _apply(
                                view.selection.toggle(facet.code, value),
                              ),
                      ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s8,
              AppSpacing.s20,
              MediaQuery.paddingOf(context).bottom + AppSpacing.s16,
            ),
            child: AppButton(
              label: 'Показать ${counted(total, 'товар', 'товара', 'товаров')}',
              loading: view.refreshing,
              onPressed: () => context.pop(),
            ),
          ),
        ],
      ),
    );
  }

  List<FacetItem> _visible(Facet facet) {
    if (facet.items.length <= 8 || _expanded.contains(facet.code)) {
      return facet.items;
    }
    return facet.items.take(8).toList();
  }

  void _apply(CatalogSelection selection) {
    ref.read(catalogProvider(widget.scope).notifier).apply(selection);
  }
}

class _Price extends ConsumerStatefulWidget {
  const _Price({required this.scope, required this.view, required this.facet});

  final String scope;
  final CatalogView view;
  final Facet facet;

  @override
  ConsumerState<_Price> createState() => _PriceState();
}

class _PriceState extends ConsumerState<_Price> {
  RangeValues? _drag;

  @override
  Widget build(BuildContext context) {
    final facet = widget.facet;
    final view = widget.view;
    final min = facet.min!.toDouble();
    final max = facet.max!.toDouble();
    if (min >= max) {
      return _Section(
        title: facet.name,
        child: Text(formatRubles(facet.min!), style: AppTextStyles.textM),
      );
    }
    final from = (view.selection.priceFrom ?? facet.from ?? facet.min)!
        .toDouble();
    final to = (view.selection.priceTo ?? facet.to ?? facet.max)!.toDouble();
    final values =
        _drag ?? RangeValues(from.clamp(min, max), to.clamp(min, max));
    return _Section(
      title: facet.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RangeSlider(
            values: values,
            min: min,
            max: max,
            activeColor: AppColors.controlPrimary,
            inactiveColor: AppColors.controlTertiary,
            onChanged: view.refreshing
                ? null
                : (next) => setState(() => _drag = next),
            onChangeEnd: view.refreshing
                ? null
                : (next) {
                    setState(() => _drag = null);
                    ref
                        .read(catalogProvider(widget.scope).notifier)
                        .apply(
                          CatalogSelection(
                            path: view.selection.path,
                            sort: view.selection.sort,
                            order: view.selection.order,
                            filters: view.selection.filters,
                            priceFrom: next.start.round(),
                            priceTo: next.end.round(),
                            q: view.selection.q,
                          ),
                        );
                  },
          ),
          Text(
            'от ${formatRubles(values.start.round())}  –  до ${formatRubles(values.end.round())}'
                .toUpperCase(),
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.title,
    required this.items,
    required this.more,
    required this.onMore,
    required this.onTap,
  });

  final String title;
  final List<FacetItem> items;
  final bool more;
  final VoidCallback onMore;
  final void Function(String value)? onTap;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            _Hit(
              selected: item.checked,
              label: item.title,
              hex: item.hex,
              onTap: onTap == null ? null : () => onTap!(item.value),
            ),
          if (more)
            _Hit(selected: false, label: AppText.showMore, onTap: onMore),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s16,
        AppSpacing.s20,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              title.toUpperCase(),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _Hit extends StatelessWidget {
  const _Hit({
    required this.selected,
    required this.label,
    required this.onTap,
    this.hex,
  });

  final bool selected;
  final String label;
  final VoidCallback? onTap;
  final String? hex;

  @override
  Widget build(BuildContext context) {
    final color = _hex(hex);
    return SizedBox(
      height: 44,
      child: InkWell(
        onTap: onTap,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            height: 24,
            child: Row(
              children: [
                if (color != null) ...[
                  Container(
                    width: 12,
                    height: 12,
                    color: color,
                    foregroundDecoration: BoxDecoration(
                      border: Border.all(color: AppColors.controlBorder),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                ],
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (selected
                                ? AppTextStyles.textMSemibold
                                : AppTextStyles.textM)
                            .copyWith(
                              color: selected
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color? _hex(String? value) {
  if (value == null || !value.startsWith('#') || value.length != 7) return null;
  final parsed = int.tryParse(value.substring(1), radix: 16);
  if (parsed == null) return null;
  return Color(0xFF000000 | parsed);
}
