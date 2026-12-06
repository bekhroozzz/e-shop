import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/sheet_page.dart';
import '../../web_pages.dart';
import '../city/city_picker.dart';
import 'product_controller.dart';
import 'product_page.dart';

part 'product_sheets.dart';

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
            child: AppImage(
              fit.sketch,
              width: double.infinity,
              fit: BoxFit.contain,
              placeholder: const SizedBox.shrink(),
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

String _tail(ProductDelivery delivery) {
  final when = _when(delivery.date);
  final price = delivery.price;
  final cost = price == null
      ? ''
      : price == 0
      ? 'бесплатно'
      : 'от ${formatRubles(price)}';
  return [?when, if (cost.isNotEmpty) cost].join(' — ');
}

String? _when(DateTime? date) {
  if (date == null) return null;
  final local = date.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final today = DateTime.now();
  final start = DateTime(today.year, today.month, today.day);
  if (day == start) return 'сегодня';
  if (day == start.add(const Duration(days: 1))) return 'завтра';
  return dayMonth(local);
}

String _stores(int count, {required bool inPlace}) {
  return inPlace
      ? counted(count, 'магазине', 'магазинах', 'магазинах')
      : counted(count, 'магазина', 'магазинов', 'магазинов');
}
