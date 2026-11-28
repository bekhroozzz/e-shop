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

List<WishItem> readWishlist(Object? data) {
  if (data is! Map) return const [];
  final items = data['items'] ?? data['elements'];
  return [
    for (final card in readLinkedList(items))
      if (card.linkedProducts.isNotEmpty)
        WishItem(
          id: card.linkedProducts.first.id,
          code: card.linkedProducts.first.code,
          name: card.linkedProducts.first.name,
          price: card.linkedProducts.first.price,
          oldPrice: card.linkedProducts.first.oldPrice,
          badges: [
            for (final label in card.linkedProducts.first.labels) label.name,
          ],
          image: productImage(card.linkedProducts.first),
        ),
  ];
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
