part of 'product_info.dart';

class SizeChartPage extends StatefulWidget {
  const SizeChartPage({super.key, required this.fit});

  final ProductFit fit;

  @override
  State<SizeChartPage> createState() => _SizeChartPageState();
}

class _SizeChartPageState extends State<SizeChartPage> {
  var _size = 0;

  @override
  Widget build(BuildContext context) {
    final fit = widget.fit;
    final selected = fit.sizes.isEmpty
        ? null
        : fit.sizes[_size.clamp(0, fit.sizes.length - 1)];
    return SheetPage(
      title: AppText.sizeTable,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s40,
          AppSpacing.s16,
          AppSpacing.s40,
          AppSpacing.s40,
        ),
        children: [
          _Sizes(
            fit: fit,
            selected: selected,
            onSelect: (index) => setState(() => _size = index),
          ),
        ],
      ),
    );
  }
}

class ShopsPage extends ConsumerStatefulWidget {
  const ShopsPage({super.key, required this.code, required this.initial});

  final String code;
  final ProductDetails initial;

  @override
  ConsumerState<ShopsPage> createState() => _ShopsPageState();
}

class _ShopsPageState extends ConsumerState<ShopsPage> {
  var _size = 0;

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productProvider(widget.code)).value;
    final details = product?.details ?? widget.initial;
    final labels = details.sizes.map((size) => size.name).toList();
    final selected = labels.isEmpty
        ? ''
        : labels[_size.clamp(0, labels.length - 1)];
    final shops = [
      for (final shop in details.shops)
        if (selected.isEmpty ||
            shop.sizes.isEmpty ||
            shop.sizes.contains(selected))
          shop,
    ];
    final city = ref.watch(cityProvider);
    final cityName = city.chosen || details.cityName.isEmpty
        ? city.name
        : details.cityName;
    return SheetPage(
      title: 'Наличие в магазинах',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s40,
          AppSpacing.s16,
          AppSpacing.s40,
          AppSpacing.s40,
        ),
        children: [
          GestureDetector(
            onTap: () => showCities(context),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.controlSecondary),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s12,
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/pin.svg',
                      width: 16,
                      height: 16,
                      colorFilter: const ColorFilter.mode(
                        AppColors.textPrimary,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(child: Text(cityName, style: AppTextStyles.textS)),
                    Transform.rotate(
                      angle: 1.5708,
                      child: SvgPicture.asset(
                        'assets/icons/profile_chevron.svg',
                        width: 16,
                        height: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          if (labels.isNotEmpty)
            _Chips(
              labels: labels,
              selected: _size.clamp(0, labels.length - 1),
              onSelect: (index) => setState(() => _size = index),
            ),
          const SizedBox(height: AppSpacing.s8),
          for (final shop in shops)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shop.name, style: AppTextStyles.textS),
                        if (shop.address.isNotEmpty)
                          Text(
                            shop.address,
                            style: AppTextStyles.textS.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (shop.phone.isNotEmpty)
                    IconButton(
                      onPressed: () =>
                          launchUrl(Uri.parse('tel:${shop.phone}')),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 24,
                        height: 24,
                      ),
                      icon: SvgPicture.asset(
                        'assets/icons/profile_phone.svg',
                        width: 16,
                        height: 16,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
