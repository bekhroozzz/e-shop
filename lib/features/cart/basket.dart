class BasketView {
  const BasketView({
    required this.lines,
    required this.sum,
    this.promoCode,
    this.promoApplied = false,
    this.promoError,
    this.notice,
  });

  final List<BasketLine> lines;
  final int? sum;
  final String? promoCode;
  final bool promoApplied;
  final String? promoError;
  final String? notice;

  int get count => lines.fold(0, (sum, line) => sum + line.quantity);

  List<BasketLine> get available => [
    for (final line in lines)
      if (line.canBuy) line,
  ];

  List<BasketLine> get unavailable => [
    for (final line in lines)
      if (!line.canBuy) line,
  ];

  bool get isEmpty => lines.isEmpty;

  BasketView copy({String? notice}) {
    return BasketView(
      lines: lines,
      sum: sum,
      promoCode: promoCode,
      promoApplied: promoApplied,
      promoError: promoError,
      notice: notice,
    );
  }
}

class BasketLine {
  const BasketLine({
    required this.basketId,
    required this.productId,
    required this.name,
    required this.picture,
    required this.price,
    required this.basePrice,
    required this.quantity,
    required this.canBuy,
    required this.article,
    required this.size,
    required this.color,
    required this.limit,
  });

  final int basketId;
  final int productId;
  final String name;
  final String picture;
  final int price;
  final int basePrice;
  final int quantity;
  final bool canBuy;
  final String article;
  final String size;
  final String color;
  final int? limit;
}

BasketView readBasket(Object? data) {
  final root = data is Map ? data : const {};
  final basket = root['basket'] is Map ? root['basket'] as Map : root;
  final products = basket['products'];
  return BasketView(
    lines: [
      if (products is List)
        for (final item in products)
          if (item is Map) _line(item),
    ].whereType<BasketLine>().toList(),
    sum: _int(basket['sum']),
    promoCode: basket['promoCode'] is String
        ? basket['promoCode'] as String
        : null,
    promoApplied: basket['promoApplied'] == true,
    promoError: basket['promoError'] is String
        ? basket['promoError'] as String
        : null,
  );
}

BasketLine? _line(Map item) {
  final basketId = _int(item['basketId']);
  final productId = _int(item['productId']);
  if (basketId == null || productId == null) return null;
  final info = item['additionalInfo'];
  final extra = info is Map ? info : const {};
  return BasketLine(
    basketId: basketId,
    productId: productId,
    name: item['name'] is String ? item['name'] as String : '',
    picture: item['picture'] is String ? item['picture'] as String : '',
    price: _int(item['price']) ?? 0,
    basePrice: _int(item['basePrice']) ?? _int(item['price']) ?? 0,
    quantity: _int(item['quantity']) ?? 1,
    canBuy: item['canBuy'] != false,
    article: extra['artnumber'] is String ? extra['artnumber'] as String : '',
    size: extra['size'] is String ? extra['size'] as String : '',
    color: extra['color'] is String ? extra['color'] as String : '',
    limit: _int(extra['limit']),
  );
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is double && value.isFinite) return value.toInt();
  return null;
}
