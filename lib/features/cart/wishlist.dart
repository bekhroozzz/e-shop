class WishItem {
  const WishItem({
    required this.id,
    this.code,
    required this.name,
    this.price,
    this.oldPrice,
    this.badges = const [],
    this.image,
  });

  final int id;
  final String? code;
  final String name;
  final int? price;
  final int? oldPrice;
  final List<String> badges;
  final String? image;
}

/// `GET /api/catalog/favorite-products` is a list of `{ productId, date }`.
List<int> readFavoriteIds(Object? data) {
  if (data is! List) return const [];
  final ids = <int>[];
  for (final item in data) {
    if (item is! Map) continue;
    final id = _int(item['productId']);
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
    final id = _int(product['id']);
    final name = product['name'];
    if (id == null || name is! String || name.isEmpty) continue;
    final code = product['code'];
    final labels = product['labels'];
    result.add(
      WishItem(
        id: id,
        code: code is String ? code : null,
        name: name,
        price: _int(product['price']),
        oldPrice: _int(product['oldPrice']),
        badges: [
          if (labels is List)
            for (final label in labels)
              if (label is Map && label['name'] is String)
                label['name'] as String,
        ],
        image: _image(product['images']),
      ),
    );
  }
  return result;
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

/// `pagination.pages` on `GET /api/catalog/favorite-products/full`.
int? wishlistPages(Object? data) {
  if (data is! Map) return null;
  final pagination = data['pagination'];
  if (pagination is! Map) return null;
  return _int(pagination['pages']);
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num && value == value.roundToDouble()) return value.toInt();
  return null;
}
