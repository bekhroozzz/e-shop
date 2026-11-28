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
  final List<String> shops;
  final int? rating;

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

class ProductColor {
  const ProductColor({
    required this.productId,
    required this.name,
    required this.hex,
    required this.selected,
  });

  final int? productId;
  final String name;
  final String? hex;
  final bool selected;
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
  const ProductDelivery({required this.name, required this.price});

  final String name;
  final int? price;
}

class ProductRail {
  const ProductRail({required this.title, required this.items});

  final String title;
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
  });

  final String? code;
  final String name;
  final int? price;
  final int? oldPrice;
  final String? image;
  final List<String> badges;
}

ProductDetails readProduct(Object? data) {
  final json = data is Map ? data : const {};
  final care = json['careAndConsist'];
  final careMap = care is Map ? care : const {};
  return ProductDetails(
    name: _string(json['name']),
    article: _string(json['article']),
    description: _string(json['description']),
    labels: _strings(json['labels']),
    images: _images(json['media']),
    price: _int(json['price']),
    oldPrice: _int(json['oldPrice']),
    colors: _colors(json['colors']),
    sizes: _sizes(json['sizes']),
    available: json['available'] != false,
    saleSoon: json['saleSoon'] == true,
    unavailableText: _string(json['unavailableText']),
    consist: _string(careMap['consist']),
    care: _string(careMap['care']),
    deliveries: _deliveries(json['deliveries']),
    shops: _shops(json['availableShops']),
    rating: _int(json['rating']),
  );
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
          code: product.code,
          name: product.name,
          price: product.price,
          oldPrice: product.oldPrice,
          image: productImage(product),
          badges: [for (final label in product.labels) label.name],
        ),
      );
    }
    if (items.isEmpty) continue;
    rails.add(ProductRail(title: title, items: items));
  }
  return rails;
}

List<String> _images(Object? media) {
  if (media is! Map) return const [];
  final images = media['images'];
  if (images is! List) return const [];
  return [
    for (final image in images)
      if (image is Map)
        if (_string(image['srcX2']).isNotEmpty)
          _string(image['srcX2'])
        else if (_string(image['src']).isNotEmpty)
          _string(image['src']),
  ];
}

List<ProductColor> _colors(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map)
        ProductColor(
          productId: _int(item['productId']),
          name: _string(item['name']),
          hex: item['hex'] is String ? item['hex'] as String : null,
          selected: item['selected'] == true,
        ),
  ];
}

List<ProductSize> _sizes(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && _string(item['name']).isNotEmpty)
        ProductSize(
          id: _int(item['id']),
          name: _string(item['name']),
          available: item['available'] != false,
          note: _string(item['availableText']),
        ),
  ];
}

List<ProductDelivery> _deliveries(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && _string(item['name']).isNotEmpty)
        ProductDelivery(
          name: _string(item['name']),
          price: _int(item['priceFrom']),
        ),
  ];
}

List<String> _shops(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map && item['shop'] is Map)
        if (_string((item['shop'] as Map)['name']).isNotEmpty)
          _string((item['shop'] as Map)['name']),
  ];
}

List<String> _strings(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is String && item.isNotEmpty) item,
  ];
}

String _string(Object? value) => value is String ? value : '';

int? _int(Object? value) {
  if (value is int) return value;
  if (value is double && value.isFinite) return value.toInt();
  return null;
}
