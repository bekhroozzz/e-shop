import '../../core/format.dart';
import '../catalog/catalog_query.dart';

class WishItem {
  const WishItem({
    required this.id,
    this.code,
    required this.name,
    this.price,
    this.oldPrice,
    this.badges = const [],
    this.image,
    this.photos = const [],
    this.video,
    this.flatImage,
    this.color = '',
    this.sizes = const [],
    this.forSale = true,
  });

  final int id;
  final String? code;
  final String name;
  final int? price;
  final int? oldPrice;
  final List<String> badges;
  final String? image;

  /// Slider frames, same order as a catalog card. Empty falls back to [image].
  final List<String> photos;

  /// Looping clip when the catalog card would play one.
  final String? video;

  /// Product-only photo. The added-to-cart sheet prefers this over [image].
  final String? flatImage;
  final String color;
  final List<WishSize> sizes;

  /// False when the color is unavailable or still coming soon.
  final bool forSale;
}

class WishSize {
  const WishSize({
    required this.id,
    required this.name,
    required this.available,
    this.note = '',
  });

  final int? id;
  final String name;
  final bool available;
  final String note;
}

/// Selected color on `GET /api/catalog/product/{code}/`. That id is what
/// `POST /api/catalog/favorite-products` accepts. A size offer is rejected.
int? favoriteColorId(Object? data) {
  if (data is! Map) return null;
  final colors = data['colors'];
  if (colors is! List) return null;
  for (final item in colors) {
    if (item is! Map || item['selected'] != true) continue;
    final id = readInt(item['productId']);
    if (id != null) return id;
  }
  return null;
}

/// Wishlist stores the color id. A cart line's productId is the size offer.
int cartFavoriteId({
  required int offerId,
  String? code,
  List<WishItem>? wishes,
}) {
  final items = wishes;
  if (items != null) {
    for (final item in items) {
      for (final size in item.sizes) {
        if (size.id == offerId) return item.id;
      }
    }
    for (final item in items) {
      if (item.id == offerId) return item.id;
      if (code != null && item.code == code) return item.id;
    }
  }
  return offerId;
}

/// `GET /api/catalog/favorite-products` is a list of `{ productId, date }`.
List<int> readFavoriteIds(Object? data) {
  if (data is! List) return const [];
  final ids = <int>[];
  for (final item in data) {
    if (item is! Map) continue;
    final id = readInt(item['productId']);
    if (id != null) ids.add(id);
  }
  return ids;
}

/// Parsed by hand: the generated `Product2` fails on live `images` and
/// `dimensionGrid`. The favorite is the `selected` color, else the first.
List<WishItem> readWishlist(Object? data) {
  if (data is! Map) return const [];
  final cards = data['items'] ?? data['elements'];
  if (cards is! List) return const [];
  final result = <WishItem>[];
  for (final card in cards) {
    final products = card is Map ? card['linkedProducts'] : null;
    if (products is! List) continue;
    final maps = products.whereType<Map>();
    if (maps.isEmpty) continue;
    final product = maps.firstWhere(
      (item) => item['selected'] == true,
      orElse: () => maps.first,
    );
    final id = readInt(product['id']);
    final name = product['name'];
    if (id == null || name is! String || name.isEmpty) continue;
    final code = product['code'];
    final labels = product['labels'];
    final media = catalogCardMediaFromMap(product);
    result.add(
      WishItem(
        id: id,
        code: code is String ? code : null,
        name: name,
        price: readInt(product['price']),
        oldPrice: readInt(product['oldPrice']),
        badges: [
          if (labels is List)
            for (final label in labels)
              if (label is Map && label['name'] is String)
                label['name'] as String,
        ],
        image: _image(product['images']),
        photos: media.urls,
        video: media.video,
        flatImage:
            _image(product['etchingsImages']) ?? _image(product['etchings']),
        color: _colorName(product['color']),
        sizes: _sizes(product['sizes']),
        forSale: product['available'] != false && product['saleSoon'] != true,
      ),
    );
  }
  return result;
}

String _colorName(Object? value) {
  if (value is! Map) return '';
  final name = value['name'];
  return name is String ? name : '';
}

/// Wishlist `/full` gives a list of urls, the catalog gives `{medium: [{src}]}`.
String? _image(Object? images) {
  if (images is List) {
    final first = images.firstOrNull;
    return first is String ? first : null;
  }
  if (images is! Map) return null;
  for (final size in const ['medium', 'small', 'large']) {
    final set = images[size];
    if (set is List && set.isNotEmpty && set.first is Map) {
      final src = (set.first as Map)['src'];
      if (src is String) return src;
    }
  }
  return null;
}

List<WishSize> _sizes(Object? value) {
  if (value is! List) return const [];
  final sizes = <WishSize>[];
  for (final item in value) {
    if (item is! Map) continue;
    final name = item['name'];
    if (name is! String || name.isEmpty) continue;
    final note = item['availableText'];
    sizes.add(
      WishSize(
        id: readInt(item['id']),
        name: name,
        available: item['available'] != false,
        note: note is String ? note : '',
      ),
    );
  }
  return sizes;
}

/// `pagination.pages` on `GET /api/catalog/favorite-products/full`.
int? wishlistPages(Object? data) {
  if (data is! Map) return null;
  final pagination = data['pagination'];
  if (pagination is! Map) return null;
  return readInt(pagination['pages']);
}
