import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../web_pages.dart';
import 'product_controller.dart';
import 'product_page.dart';

class ProductInfo extends ConsumerStatefulWidget {
  const ProductInfo({super.key, required this.code, required this.details});

  final String code;
  final ProductDetails details;

  @override
  ConsumerState<ProductInfo> createState() => _ProductInfoState();
}

class _ProductInfoState extends ConsumerState<ProductInfo> {
  final _open = <String>{};
  var _size = 0;

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final city = ref.watch(cityProvider);
    final cityName = city.chosen || details.cityName.isEmpty
        ? city.name
        : details.cityName;
    final garments = details.fit.sizes;
    final selected = garments.isEmpty
        ? null
        : garments[_size.clamp(0, garments.length - 1)];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s40),
      child: Column(
        children: [
          _Section(
            title: AppText.payAndDelivery,
            open: _open.contains(AppText.payAndDelivery),
            onToggle: () => _toggle(AppText.payAndDelivery),
            child: _Delivery(
              details: details,
              cityName: cityName,
              onCity: () => _cities(context),
              onShops: details.shops.isEmpty ? null : () => _shops(context),
            ),
          ),
          if (!details.fit.isEmpty)
            _Section(
              title: AppText.productSizes,
              open: _open.contains(AppText.productSizes),
              onToggle: () => _toggle(AppText.productSizes),
              child: _Sizes(
                fit: details.fit,
                selected: selected,
                onSelect: (index) => setState(() => _size = index),
                onChart: () => showSizeChart(context, details.fit),
              ),
            ),
          if (details.consist.isNotEmpty ||
              details.care.isNotEmpty ||
              details.careSteps.isNotEmpty)
            _Section(
              title: AppText.composition,
              open: _open.contains(AppText.composition),
              onToggle: () => _toggle(AppText.composition),
              child: _Care(details: details),
            ),
          _Section(
            title: AppText.reviews,
            open: false,
            rating: details.rating,
            onToggle: null,
          ),
          if (details.shops.isNotEmpty)
            _Section(
              title:
                  'Наличие в ${_stores(details.shops.length, inPlace: true)}',
              open: false,
              onToggle: () => _shops(context),
            ),
        ],
      ),
    );
  }

  void _toggle(String title) {
    setState(() {
      if (!_open.add(title)) _open.remove(title);
    });
  }

  void _shops(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            ShopsPage(code: widget.code, initial: widget.details),
      ),
    );
  }

  void _cities(BuildContext context) => showCities(context);
}

void showSizeChart(BuildContext context, ProductFit fit) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (context) => SizeChartPage(fit: fit)),
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.open,
    required this.onToggle,
    this.child,
    this.rating,
  });

  final String title;
  final bool open;
  final VoidCallback? onToggle;
  final Widget? child;
  final int? rating;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton(
            onPressed: onToggle,
            style: TextButton.styleFrom(
              minimumSize: const Size(double.infinity, 24),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: AppColors.textPrimary,
              disabledForegroundColor: AppColors.textPrimary,
              alignment: Alignment.centerLeft,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: AppTextStyles.buttonS,
                  ),
                ),
                if (rating != null && rating! > 0) ...[
                  SvgPicture.asset(
                    'assets/icons/product_star.svg',
                    width: 12,
                    height: 12,
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  Text(
                    '$rating',
                    style: AppTextStyles.textS.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                ],
                if (child != null)
                  open
                      ? SvgPicture.asset(
                          'assets/icons/minus.svg',
                          width: 16,
                          height: 16,
                        )
                      : SvgPicture.asset(
                          'assets/icons/product_plus.svg',
                          width: 16,
                          height: 16,
                        ),
              ],
            ),
          ),
          if (open && child != null)
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.s12,
                bottom: AppSpacing.s12,
              ),
              child: child,
            ),
        ],
      ),
    );
  }
}

class _Delivery extends StatelessWidget {
  const _Delivery({
    required this.details,
    required this.cityName,
    required this.onCity,
    required this.onShops,
  });

  final ProductDetails details;
  final String cityName;
  final VoidCallback onCity;
  final VoidCallback? onShops;

  @override
  Widget build(BuildContext context) {
    final points = details.points;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (points != null && points > 0) ...[
          Text(
            'Начислим ${formatPoints(points).replaceAll(' Б', '')} бонусов',
            style: AppTextStyles.textS,
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
        _IconRow(
          icon: 'assets/icons/pin.svg',
          onTap: onCity,
          child: Text.rich(
            TextSpan(
              style: AppTextStyles.textS,
              children: [
                const TextSpan(text: 'Город доставки — '),
                TextSpan(
                  text: cityName,
                  style: const TextStyle(decoration: TextDecoration.underline),
                ),
              ],
            ),
          ),
        ),
        for (final delivery in details.deliveries) ...[
          const SizedBox(height: AppSpacing.s8),
          _IconRow(
            iconUrl: delivery.icon,
            child: delivery.store && onShops != null
                ? _StoreLine(
                    count: _stores(details.shops.length, inPlace: false),
                    tail: _tail(delivery),
                    onTap: onShops!,
                  )
                : Text(_line(delivery), style: AppTextStyles.textS),
          ),
        ],
      ],
    );
  }

  String _line(ProductDelivery delivery) {
    final tail = _tail(delivery);
    if (tail.isEmpty) return delivery.name;
    return '${delivery.name}, $tail';
  }
}

class _StoreLine extends StatelessWidget {
  const _StoreLine({
    required this.count,
    required this.tail,
    required this.onTap,
  });

  final String count;
  final String tail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppTextStyles.textS,
        children: [
          const TextSpan(text: 'Самовывоз из '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: onTap,
              child: Text(
                count,
                style: AppTextStyles.textS.copyWith(
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          if (tail.isNotEmpty) TextSpan(text: ', $tail'),
        ],
      ),
    );
  }
}

class _IconRow extends StatelessWidget {
  const _IconRow({required this.child, this.icon, this.iconUrl, this.onTap});

  final Widget child;
  final String? icon;
  final String? iconUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Glyph(asset: icon, url: iconUrl),
        const SizedBox(width: AppSpacing.s16),
        Expanded(child: child),
      ],
    );
    if (onTap == null) return row;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: row,
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph({this.asset, this.url});

  final String? asset;
  final String? url;

  @override
  Widget build(BuildContext context) {
    const ink = ColorFilter.mode(AppColors.textPrimary, BlendMode.srcIn);
    final picture = asset != null
        ? SvgPicture.asset(asset!, width: 16, height: 16, colorFilter: ink)
        : url != null
        ? SvgPicture.network(url!, width: 16, height: 16)
        : const SizedBox(width: 16, height: 16);
    return SizedBox(width: 16, height: 16, child: picture);
  }
}

class _Sizes extends StatelessWidget {
  const _Sizes({
    required this.fit,
    required this.selected,
    required this.onSelect,
    this.onChart,
  });

  final ProductFit fit;
  final GarmentSize? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback? onChart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (fit.sizes.isNotEmpty)
          _Chips(
            labels: [for (final size in fit.sizes) size.name],
            selected: fit.sizes.indexOf(selected ?? fit.sizes.first),
            onSelect: onSelect,
          ),
        if (selected != null && selected!.measures.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s8),
          Text('ОБМЕРЫ ИЗДЕЛИЯ:', style: AppTextStyles.textS),
          const SizedBox(height: AppSpacing.s8),
          for (final measure in selected!.measures) ...[
            _Measure(measure: measure),
            const SizedBox(height: AppSpacing.s4),
          ],
        ],
        if (fit.sketch != null) ...[
          const SizedBox(height: AppSpacing.s16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: Image.network(
              fit.sketch!,
              width: double.infinity,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ),
        ],
        if (fit.chart.columns.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s16),
          GestureDetector(
            onTap: onChart,
            child: Text(
              'ТАБЛИЦА РАЗМЕРОВ',
              style: AppTextStyles.buttonS.copyWith(
                decoration: onChart == null ? null : TextDecoration.underline,
              ),
            ),
          ),
          if (fit.chart.note.isNotEmpty)
            Text(fit.chart.note, style: AppTextStyles.textS),
          const SizedBox(height: AppSpacing.s8),
          _Grid(chart: fit.chart),
        ],
      ],
    );
  }
}

class _Measure extends StatelessWidget {
  const _Measure({required this.measure});

  final GarmentMeasure measure;

  @override
  Widget build(BuildContext context) {
    final value = measure.value.contains('см')
        ? measure.value
        : '${measure.value} см';
    return Row(
      children: [
        Text(
          '${measure.number}. ${measure.name}',
          style: AppTextStyles.cardNameS,
        ),
        Expanded(
          child: Text(
            ' ·' * 40,
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: AppTextStyles.cardNameS.copyWith(
              color: AppColors.textPrimaryDisabled,
            ),
          ),
        ),
        Text(value, style: AppTextStyles.textS),
      ],
    );
  }
}

class _Care extends StatelessWidget {
  const _Care({required this.details});

  final ProductDetails details;

  @override
  Widget build(BuildContext context) {
    final steps = details.careSteps.isNotEmpty
        ? details.careSteps
        : [if (details.care.isNotEmpty) details.care];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (details.consist.isNotEmpty)
          Text(details.consist, style: AppTextStyles.textS),
        for (final step in steps) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(step, style: AppTextStyles.textS),
        ],
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => onSelect(i),
              child: Container(
                height: 24,
                alignment: Alignment.center,
                color: i == selected ? AppColors.controlPrimary : null,
                foregroundDecoration: BoxDecoration(
                  border: i == selected
                      ? null
                      : Border.all(color: AppColors.controlBorder),
                ),
                child: Text(
                  labels[i].toUpperCase(),
                  style: AppTextStyles.textS.copyWith(
                    color: i == selected
                        ? AppColors.textInversion
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.chart});

  final SizeChart chart;

  @override
  Widget build(BuildContext context) {
    final columns = chart.columns;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GridLine(label: 'INT', values: columns, head: true),
          for (final row in chart.rows)
            _GridLine(label: row.name, values: row.values),
        ],
      ),
    );
  }
}

class _GridLine extends StatelessWidget {
  const _GridLine({
    required this.label,
    required this.values,
    this.head = false,
  });

  final String label;
  final List<String> values;
  final bool head;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.caption.copyWith(
      color: head ? AppColors.textSecondary : AppColors.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Row(
        children: [
          SizedBox(width: 88, child: Text(label.toUpperCase(), style: style)),
          for (final value in values)
            SizedBox(
              width: 36,
              child: Text(value, textAlign: TextAlign.center, style: style),
            ),
        ],
      ),
    );
  }
}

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
    return _Page(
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
    return _Page(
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

void showCities(BuildContext context) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const CitiesPage()));
}

List<CityOption>? _cityCatalog;
Future<List<CityOption>>? _cityCatalogInFlight;

/// One `GET /api/location/cities/` for the process. A failed fetch is dropped.
Future<List<CityOption>> loadCityCatalog(
  Future<List<CityOption>> Function() fetch,
) {
  final ready = _cityCatalog;
  if (ready != null) return Future.value(ready);
  final pending = _cityCatalogInFlight;
  if (pending != null) return pending;

  late final Future<List<CityOption>> future;
  future = fetch().then((list) {
    _cityCatalog = list;
    if (identical(_cityCatalogInFlight, future)) _cityCatalogInFlight = null;
    return list;
  }, onError: (Object error, StackTrace stack) {
    if (identical(_cityCatalogInFlight, future)) _cityCatalogInFlight = null;
    Error.throwWithStackTrace(error, stack);
  });
  _cityCatalogInFlight = future;
  return future;
}

void resetCityCatalog() {
  _cityCatalog = null;
  _cityCatalogInFlight = null;
}

/// `null` keeps the catalog. Three or more characters search by name.
String? citySearchQuery(String raw) {
  final query = raw.trim();
  if (query.length < 3) return null;
  return query;
}

class CityOption {
  const CityOption({
    required this.id,
    required this.name,
    required this.locationName,
    this.fias,
    this.region = '',
  });

  final int id;
  final String name;
  final String locationName;
  final String? fias;
  final String region;
}

/// Live `additionalInfo` is a map with a string array, or null. `City.fromJson` rejects both.
List<CityOption> citiesFromJson(Object? data) {
  if (data is! List) return const [];
  final cities = <CityOption>[];
  for (final item in data) {
    if (item is! Map) continue;
    final id = item['id'];
    final name = item['name'];
    if (id is! num || name is! String || name.isEmpty) continue;
    final place = item['locationName'];
    final fias = item['fias'];
    final region = item['region'];
    cities.add(
      CityOption(
        id: id.toInt(),
        name: name,
        locationName: place is String ? place : '',
        fias: fias is String && fias.isNotEmpty ? fias : null,
        region: region is String ? region : '',
      ),
    );
  }
  return cities;
}

class CitiesPage extends ConsumerStatefulWidget {
  const CitiesPage({super.key});

  @override
  ConsumerState<CitiesPage> createState() => _CitiesPageState();
}

class _CitiesPageState extends ConsumerState<CitiesPage> {
  final _query = TextEditingController();
  Timer? _debounce;
  var _catalog = const <CityOption>[];
  var _shown = const <CityOption>[];
  var _loading = true;
  var _failed = false;
  var _token = 0;

  @override
  void initState() {
    super.initState();
    final cached = _cityCatalog;
    if (cached != null) {
      _catalog = cached;
      _shown = cached;
      _loading = false;
    } else {
      _loadCatalog();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    final query = citySearchQuery(value);
    if (query == null) {
      _token++;
      if (_catalog.isEmpty) {
        _loadCatalog();
        return;
      }
      setState(() {
        _shown = _catalog;
        _failed = false;
        _loading = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _loadSearch(query);
    });
  }

  Future<void> _loadCatalog() async {
    final token = ++_token;
    if (!_loading || _failed) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }
    try {
      final list = await _get(null);
      if (!mounted || token != _token) return;
      setState(() {
        _catalog = list;
        _shown = list;
        _loading = false;
      });
    } on Object {
      if (!mounted || token != _token) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _loadSearch(String query) async {
    final token = ++_token;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final list = await _get(query);
      if (!mounted || token != _token) return;
      setState(() {
        _shown = list;
        _loading = false;
      });
    } on Object {
      if (!mounted || token != _token) return;
      setState(() {
        _shown = const [];
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<List<CityOption>> _get(String? query) {
    if (query == null) {
      final dio = ref.read(dioProvider);
      return loadCityCatalog(() async {
        final response = await dio.get<Object?>('/api/location/cities/');
        return citiesFromJson(response.data);
      });
    }
    return _search(query);
  }

  Future<List<CityOption>> _search(String query) async {
    final response = await ref.read(dioProvider).get<Object?>(
      '/api/location/cities/by-name/',
      queryParameters: {'city': query},
    );
    return citiesFromJson(response.data);
  }

  void _retry() {
    final query = citySearchQuery(_query.text);
    if (query == null) {
      _loadCatalog();
    } else {
      _loadSearch(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(cityProvider).id;
    return _Page(
      title: 'Ваш город',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s40,
              AppSpacing.s16,
              AppSpacing.s40,
              0,
            ),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.controlSecondary),
                ),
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
                  Expanded(
                    child: TextField(
                      controller: _query,
                      onChanged: _onQuery,
                      style: AppTextStyles.textS,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Введите название вашего города',
                        hintStyle: AppTextStyles.textS.copyWith(
                          color: AppColors.textPrimaryDisabled,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: AppLoader())
                : _failed
                ? AppErrorState(message: AppText.requestFailed, onRetry: _retry)
                : ListView(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      for (final city in _shown)
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(cityProvider.notifier)
                                .select(
                                  id: city.id,
                                  name: city.name,
                                  fias: city.fias,
                                  region: city.region,
                                );
                            Navigator.of(context).pop();
                          },
                          child: ColoredBox(
                            color: city.id == current
                                ? AppColors.loyaltyCard
                                : AppColors.backgroundBase,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s40,
                                vertical: AppSpacing.s8,
                              ),
                              child: Text(
                                city.name,
                                style: AppTextStyles.textS,
                              ),
                            ),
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

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.body});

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

String _tail(ProductDelivery delivery) {
  final when = _when(delivery.date);
  final price = delivery.price;
  final cost = price == null
      ? ''
      : price == 0
      ? 'бесплатно'
      : 'от ${formatRubles(price)}';
  return [if (when != null) when, if (cost.isNotEmpty) cost].join(' — ');
}

String? _when(DateTime? date) {
  if (date == null) return null;
  final local = date.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final today = DateTime.now();
  final start = DateTime(today.year, today.month, today.day);
  if (day == start) return 'сегодня';
  if (day == start.add(const Duration(days: 1))) return 'завтра';
  const months = [
    'января',
    'февраля',
    'марта',
    'апреля',
    'мая',
    'июня',
    'июля',
    'августа',
    'сентября',
    'октября',
    'ноября',
    'декабря',
  ];
  return '${local.day} ${months[local.month - 1]}';
}

String _stores(int count, {required bool inPlace}) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (inPlace) {
    if (mod10 == 1 && mod100 != 11) return '$count магазине';
    return '$count магазинах';
  }
  if (mod10 == 1 && mod100 != 11) return '$count магазина';
  return '$count магазинов';
}
