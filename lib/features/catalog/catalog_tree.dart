import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/api/generated/menu/models/main_menu_response.dart';
import '../../core/api/generated/menu/models/menu_item2.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../web_pages.dart';
import 'catalog_query.dart';

final menuProvider = FutureProvider<MainMenuResponse>((ref) async {
  try {
    return await ref.watch(idolApiProvider).menu.getMenuBlocks();
  } on DioException catch (error) {
    final parsed = error.error;
    if (parsed is ApiException) throw parsed;
    throw ApiException(AppText.requestFailed);
  }
});

/// The original catalog tab is three roots: women, men, lookbooks.
List<MenuItem2> catalogTabs(MainMenuResponse menu) {
  return [
    for (final item in menu.left)
      if (item.code == 'woman' ||
          item.code == 'man' ||
          item.detailPageUrl.startsWith('/lookbooks'))
        item,
  ];
}

class CatalogTreeScreen extends ConsumerStatefulWidget {
  const CatalogTreeScreen({super.key});

  @override
  ConsumerState<CatalogTreeScreen> createState() => _CatalogTreeScreenState();
}

class _CatalogTreeScreenState extends ConsumerState<CatalogTreeScreen> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider);
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: menu.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: AppLoader()),
        error: (error, _) => AppErrorState(
          message: error is ApiException
              ? error.message
              : AppText.requestFailed,
          onRetry: () => ref.invalidate(menuProvider),
        ),
        data: (data) {
          final tabs = catalogTabs(data);
          if (tabs.isEmpty) {
            return const Center(
              child: Text(AppText.emptySample, style: AppTextStyles.textM),
            );
          }
          final index = _tab.clamp(0, tabs.length - 1);
          return Column(
            children: [
              const _SearchEntry(),
              _TabRow(
                tabs: tabs,
                index: index,
                onTap: (value) => setState(() => _tab = value),
              ),
              Expanded(
                child: AppRefresh(
                  onRefresh: () => refreshPage(
                    ref,
                    () => ref.refresh(menuProvider.future).then((_) {}),
                  ),
                  child: _Branch(item: tabs[index]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s8,
          AppSpacing.s20,
          0,
        ),
        child: InkWell(
          onTap: () => context.push('/catalog/search'),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  AppText.searchHint,
                  style: AppTextStyles.textM.copyWith(
                    color: AppColors.textSecondary,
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

class _TabRow extends StatelessWidget {
  const _TabRow({required this.tabs, required this.index, required this.onTap});

  final List<MenuItem2> tabs;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        itemCount: tabs.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.s16),
        itemBuilder: (context, i) {
          final selected = i == index;
          return InkWell(
            onTap: () => onTap(i),
            child: Center(
              child: Text(
                tabs[i].title.toUpperCase(),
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
          );
        },
      ),
    );
  }
}

class _Branch extends StatelessWidget {
  const _Branch({required this.item});

  final MenuItem2 item;

  @override
  Widget build(BuildContext context) {
    final banners = item.banners ?? const [];
    final children = item.menuItems ?? const <MenuItem2>[];
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ListView(
      physics: appRefreshPhysics,
      padding: EdgeInsets.only(bottom: AppSpacing.tabBarHeight + bottom),
      children: [
        if (banners.isNotEmpty)
          SizedBox(
            height: AppSpacing.menuCardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              itemCount: banners.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.s12),
              itemBuilder: (context, index) {
                final banner = banners[index];
                return GestureDetector(
                  onTap: () => _open(context, banner.url),
                  child: Image.network(
                    banner.mobileImage,
                    width: AppSpacing.menuCardWidth,
                    height: AppSpacing.menuCardHeight,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const ColoredBox(color: AppColors.backgroundSecondary),
                  ),
                );
              },
            ),
          ),
        for (final child in children) _Row(item: child),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item});

  final MenuItem2 item;

  @override
  Widget build(BuildContext context) {
    final nested = item.menuItems ?? const <MenuItem2>[];
    if (nested.isEmpty) {
      return _Line(
        title: item.title,
        onTap: () => _open(context, item.detailPageUrl),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s8,
        AppSpacing.s20,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.menuLabelWidth,
            child: _Line(
              title: item.title,
              padded: false,
              onTap: () => _open(context, item.detailPageUrl),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final child in nested)
                  _Line(
                    title: child.title,
                    padded: false,
                    onTap: () => _open(context, child.detailPageUrl),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.title, required this.onTap, this.padded = true});

  final String title;
  final VoidCallback onTap;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 44,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: padded ? AppSpacing.s20 : 0,
            ),
            child: Text(title.toUpperCase(), style: AppTextStyles.textM),
          ),
        ),
      ),
    );
  }
}

void _open(BuildContext context, String url) {
  if (!url.startsWith('/catalog')) return;
  context.push(
    Uri(
      path: '/catalog/list',
      queryParameters: {'path': catalogSection(url)},
    ).toString(),
  );
}
