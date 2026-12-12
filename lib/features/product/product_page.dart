import '../../core/format.dart';
import '../cart/basket.dart' show productCode;
import '../catalog/catalog_query.dart';

class ProductPage {
  const ProductPage({required this.details, required this.rails});

  final ProductDetails details;
  final List<ProductRail> rails;
}

class ProductDetails {
  const ProductDetails({
    required this.name,
    required this.article,
    required this.description,
    required this.labels,
    required this.images,
    required this.price,
    required this.oldPrice,
    required this.colors,
    required this.sizes,
    required this.available,
    required this.saleSoon,
    required this.unavailableText,
    required this.consist,
    required this.care,
    required this.deliveries,
    required this.shops,
    required this.rating,
    this.points,
    this.cityName = '',
    this.fit = const ProductFit(),
    this.careSteps = const [],
    this.slides = const [],
    this.flatImage,
    this.fitting = false,
  });

  final String name;
  final String article;
  final String description;
  final List<String> labels;
  final List<String> images;
  final int? price;
  final int? oldPrice;
  final List<ProductColor> colors;
  final List<ProductSize> sizes;
  final bool available;
  final bool saleSoon;
  final String unavailableText;
  final String consist;
  final String care;
  final List<ProductDelivery> deliveries;
  final List<ProductShop> shops;
  final int? rating;
  final int? points;
  final String cityName;
  final ProductFit fit;
  final List<String> careSteps;

  /// Gallery pages in website order; [images] is their photo urls.
  final List<ProductSlide> slides;

  /// First product-only photo (no model). Null when the product has none.
  final String? flatImage;

  /// Virtual try-on is offered for this product.
  final bool fitting;

  /// A missing `available` is not treated as out of stock.
  bool get canBuy =>
      available &&
      !saleSoon &&
      (sizes.isEmpty || sizes.any((size) => size.available));

  int? get discount {
    final old = oldPrice;
    final current = price;
    if (old == null || current == null || old <= current) return null;
    return ((old - current) * 100 / old).round();
  }
}

class ProductSlide {
  const ProductSlide(this.url, {this.video = false});

  final String url;
  final bool video;
}

class ProductColor {
  const ProductColor({
    required this.productId,
    required this.name,
    required this.hex,
    required this.selected,
    this.code,
  });

  final int? productId;
  final String name;
  final String? hex;
  final bool selected;

  /// Last segment of `url`, the other color's product code.
  final String? code;
}

class ProductSize {
  const ProductSize({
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

class ProductDelivery {
  const ProductDelivery({
    required this.name,
    required this.price,
    this.date,
    this.icon,
    this.store = false,
  });

  final String name;
  final int? price;
  final DateTime? date;
  final String? icon;
  final bool store;
}

class ProductShop {
  const ProductShop({
    required this.name,
    required this.address,
    required this.phone,
    required this.sizes,
  });

  final String name;
  final String address;
  final String phone;
  final List<String> sizes;
}

class GarmentMeasure {
  const GarmentMeasure({
    required this.number,
    required this.name,
    required this.value,
  });

  final int number;
  final String name;
  final String value;
}

class GarmentSize {
  const GarmentSize({required this.name, required this.measures});

  final String name;
  final List<GarmentMeasure> measures;
}

class ChartRow {
  const ChartRow({required this.name, required this.values});

  final String name;
  final List<String> values;
}

class SizeChart {
  const SizeChart({
    this.note = '',
    this.columns = const [],
    this.rows = const [],
  });

  final String note;
  final List<String> columns;
  final List<ChartRow> rows;
}

class ProductFit {
  const ProductFit({
    this.sizes = const [],
    this.chart = const SizeChart(),
    this.sketch,
  });

  final List<GarmentSize> sizes;
  final SizeChart chart;
  final String? sketch;

  bool get isEmpty => sizes.isEmpty && chart.columns.isEmpty && sketch == null;
}

class ProductRail {
  const ProductRail({required this.title, required this.items, this.code = ''});

  final String title;
  final String code;
  final List<RailItem> items;
}

class RailItem {
  const RailItem({
    required this.code,
    required this.name,
    required this.price,
    required this.oldPrice,
    required this.image,
    required this.badges,
    this.productId,
    this.color = '',
    this.flatImage,
    List<ProductSize>? sizes,
  }) : _sizes = sizes ?? const [];

  final int? productId;
  final String? code;
  final String name;
  final String color;
  final int? price;
  final int? oldPrice;
  final String? image;

  /// Product-only photo. The added-to-cart sheet uses this, not [image].
  final String? flatImage;
  final List<String> badges;

  /// Empty when a hot reload kept an instance from before this field existed.
  final List<ProductSize>? _sizes;
  List<ProductSize> get sizes => _sizes ?? const [];
}

ProductDetails readProduct(Object? data) {
  final json = data is Map ? data : const {};
  final care = json['careAndConsist'];
  final careMap = care is Map ? care : const {};
  final slides = _slides(json);
  return ProductDetails(
    name: _string(json['name']),
    article: _string(json['article']),
    description: _string(json['description']),
    labels: _strings(json['labels']),
    images: [
      for (final slide in slides)
        if (!slide.video) slide.url,
    ],
    slides: slides,
    price: readInt(json['price']),
    oldPrice: readInt(json['oldPrice']),
    colors: _colors(json['colors']),
    sizes: _sizes(
      json['sizes'],
      onSale: json['available'] != false && json['saleSoon'] != true,
    ),
    available: json['available'] != false,
    saleSoon: json['saleSoon'] == true,
    unavailableText: _string(json['unavailableText']),
    consist: _string(careMap['consist']),
    care: _string(careMap['care']),
    deliveries: readDeliveries(json['deliveries']),
    shops: _shops(json['availableShops']),
    rating: readInt(json['rating']),
    points: readInt(json['points']),
    cityName: _cityName(json['city']),
    fit: readFit(json),
    careSteps: _careSteps(careMap['careDetailed']),
    flatImage: _pictures(json['etchingsImages']).firstOrNull,
    fitting: json['fitting'] == true,
  );
}

ProductFit readFit(Object? data) {
  if (data is! Map) return const ProductFit();
  final sketch = _string(data['sketchImage']);
  return ProductFit(
    sizes: _garments(data['productSizeMeasures']),
    chart: _chart(data['dimensionGrid']),
    sketch: sketch.isEmpty ? null : sketch,
  );
}

List<ProductDelivery> readDeliveries(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && _string(item['name']).isNotEmpty) _delivery(item),
  ];
}

List<ProductRail> readRails(Object? data) {
  if (data is! List) return const [];
  final rails = <ProductRail>[];
  for (final block in data) {
    if (block is! Map) continue;
    final title = _string(block['title']);
    if (title.isEmpty) continue;
    final items = <RailItem>[];
    for (final card in readLinkedList(block['products'])) {
      final product = card.linkedProducts.firstOrNull;
      if (product == null) continue;
      items.add(
        RailItem(
          productId: product.id,
          code: product.code,
          name: product.name,
          price: product.price,
          oldPrice: product.oldPrice,
          image: productImage(product),
          flatImage: catalogCardMedia(product, compact: true).urls.firstOrNull,
          color: product.color.name,
          badges: [for (final label in product.labels) label.name],
          sizes: [
            for (final size in product.sizes)
              ProductSize(
                id: size.id,
                name: size.name,
                available:
                    product.available != false &&
                    product.saleSoon != true &&
                    size.available,
                note: size.availableText,
              ),
          ],
        ),
      );
    }
    if (items.isEmpty) continue;
    rails.add(
      ProductRail(title: title, code: _string(block['code']), items: items),
    );
  }
  return rails;
}

/// Product-page sheet. The first `STYLE_IDEAS` or `OUTFIT_ITEMS` in the
/// order `/blocks/` returned them. `MAY_LIKE` stays on the page.
ProductRail? addedRail(List<ProductRail> rails) {
  for (final rail in rails) {
    final code = rail.code.toUpperCase();
    if (code != 'STYLE_IDEAS' && code != 'OUTFIT_ITEMS') continue;
    if (rail.items.isEmpty) continue;
    return rail;
  }
  return null;
}

/// `GET /linked/may_like/` is one block, or a list of them.
ProductRail? readMayLike(Object? data) {
  final rails = readRails(data is Map ? [data] : data);
  return rails.isEmpty ? null : rails.first;
}

/// Same order as the website gallery (`formatData` in product/[code].vue).
List<ProductSlide> _slides(Map json) {
  final media = json['media'];
  final mediaMap = media is Map ? media : const {};
  final video = mediaMap['video'];
  final videoMap = video is Map ? video : const {};
  final etchings = _pictures(json['etchingsImages']);
  final etchingSet = etchings.toSet();
  final photos = [
    for (final url in _pictures(mediaMap['images']))
      if (!etchingSet.contains(url)) url,
  ];
  final lead = photos.isNotEmpty ? photos : etchings;
  final max = _string(videoMap['max']);
  final around = _string(videoMap['video360']);
  return [
    if (lead.isNotEmpty) ProductSlide(lead.first),
    if (max.isNotEmpty) ProductSlide(max, video: true),
    for (final url in lead.skip(1)) ProductSlide(url),
    if (photos.isNotEmpty)
      for (final url in etchings) ProductSlide(url),
    if (around.isNotEmpty) ProductSlide(around, video: true),
  ];
}

List<String> _pictures(Object? value) {
  if (value is! List) return const [];
  String url(Object? item) {
    if (item is String) return item;
    if (item is! Map) return '';
    final x2 = _string(item['srcX2']);
    return x2.isNotEmpty ? x2 : _string(item['src']);
  }

  return [
    for (final item in value)
      if (url(item).isNotEmpty) url(item),
  ];
}

List<ProductColor> _colors(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map)
        ProductColor(
          productId: readInt(item['productId']),
          name: _string(item['name']),
          hex: item['hex'] is String ? item['hex'] as String : null,
          selected: item['selected'] == true,
          code: productCode(item['url']),
        ),
  ];
}

List<ProductSize> _sizes(Object? value, {required bool onSale}) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && _string(item['name']).isNotEmpty)
        ProductSize(
          id: readInt(item['id']),
          name: _string(item['name']),
          available: onSale && item['available'] != false,
          note: _string(item['availableText']),
        ),
  ];
}

ProductDelivery _delivery(Map item) {
  final name = _string(item['name']);
  final type = _string(item['type']);
  final icon = _string(item['icon']);
  return ProductDelivery(
    name: name,
    price: readInt(item['priceFrom']),
    date: _date(item['dateFrom']),
    icon: icon.isEmpty ? null : icon,
    store: type == 'omni' || name.toLowerCase().contains('самовывоз'),
  );
}

List<ProductShop> _shops(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && item['shop'] is Map)
        if (_string((item['shop'] as Map)['name']).isNotEmpty)
          ProductShop(
            name: _string((item['shop'] as Map)['name']),
            address: _string((item['shop'] as Map)['address']),
            phone: _string((item['shop'] as Map)['phone']),
            sizes: _strings(item['sizes']),
          ),
  ];
}

List<GarmentSize> _garments(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && _string(item['sizeName']).isNotEmpty)
        GarmentSize(
          name: _string(item['sizeName']),
          measures: [
            for (final measure
                in item['measures'] is List
                    ? item['measures'] as List
                    : const [])
              if (measure is Map && _string(measure['name']).isNotEmpty)
                GarmentMeasure(
                  number: readInt(measure['sketchNumber']) ?? 0,
                  name: _string(measure['name']),
                  value: _string(measure['value']),
                ),
          ],
        ),
  ];
}

SizeChart _chart(Object? data) {
  if (data is! Map) return const SizeChart();
  final grid = data['grid'];
  if (grid is! List) return SizeChart(note: _string(data['note']));
  final columns = <String>[];
  final names = <String>[];
  final bySize = <String, Map<String, String>>{};
  for (final item in grid) {
    if (item is! Map) continue;
    final size = _string(item['sizeName']);
    if (size.isEmpty) continue;
    columns.add(size);
    final measures = item['measures'];
    final map = <String, String>{};
    if (measures is List) {
      for (final measure in measures) {
        if (measure is! Map) continue;
        final name = _string(measure['name']).trim();
        if (name.isEmpty) continue;
        map[name] = _string(measure['value']);
        if (!names.contains(name)) names.add(name);
      }
    }
    bySize[size] = map;
  }
  return SizeChart(
    note: _string(data['note']),
    columns: columns,
    rows: [
      for (final name in names)
        ChartRow(
          name: name,
          values: [for (final size in columns) bySize[size]?[name] ?? ''],
        ),
    ],
  );
}

List<String> _careSteps(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && _string(item['value']).isNotEmpty)
        _string(item['value']),
  ];
}

String _cityName(Object? value) {
  if (value is! Map) return '';
  return _string(value['name']);
}

DateTime? _date(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

List<String> _strings(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is String && item.isNotEmpty) item,
  ];
}

String _string(Object? value) => value is String ? value : '';
