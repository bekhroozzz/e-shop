import '../../core/format.dart';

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

  /// Lines, not units. The navbar badge uses the same count.
  int get count => lines.length;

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
    this.code,
    this.selected = true,
    this.selectionKnown = true,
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

  /// Last segment of `link`, the `{code}` of `GET /api/catalog/product/{code}/`.
  final String? code;
  final bool selected;

  /// False when the payload had neither `selected` nor `delay`.
  final bool selectionKnown;

  BasketLine copy({int? quantity, bool? selected}) {
    return BasketLine(
      basketId: basketId,
      productId: productId,
      name: name,
      picture: picture,
      price: price,
      basePrice: basePrice,
      quantity: quantity ?? this.quantity,
      canBuy: canBuy,
      article: article,
      size: size,
      color: color,
      limit: limit,
      code: code,
      selected: selected ?? this.selected,
      selectionKnown: selectionKnown,
    );
  }
}

/// One line's unsent edit. Later fields replace earlier ones.
/// `delete` drops quantity and selected.
class BasketEdit {
  const BasketEdit({this.quantity, this.selected, this.delete = false});

  final int? quantity;
  final bool? selected;
  final bool delete;

  BasketEdit merge({int? quantity, bool? selected, bool delete = false}) {
    if (delete) return const BasketEdit(delete: true);
    return BasketEdit(
      quantity: quantity ?? this.quantity,
      selected: selected ?? this.selected,
    );
  }
}

Map<int, BasketEdit> stageEdit(
  Map<int, BasketEdit> pending, {
  required int basketId,
  int? quantity,
  bool? selected,
  bool delete = false,
}) {
  final previous = pending[basketId] ?? const BasketEdit();
  return {
    ...pending,
    basketId: previous.merge(
      quantity: quantity,
      selected: selected,
      delete: delete,
    ),
  };
}

/// Paints every pending edit onto [view]. The sum follows selected lines.
BasketView applyEdits(BasketView view, Map<int, BasketEdit> pending) {
  if (pending.isEmpty) return view;
  final lines = [
    for (final line in view.lines)
      if (pending[line.basketId]?.delete != true)
        _edited(line, pending[line.basketId]),
  ];
  var sum = 0;
  for (final line in lines) {
    if (line.selected && line.canBuy) sum += line.price * line.quantity;
  }
  return BasketView(
    lines: lines,
    sum: sum,
    promoCode: view.promoCode,
    promoApplied: view.promoApplied,
    promoError: view.promoError,
    notice: view.notice,
  );
}

BasketLine _edited(BasketLine line, BasketEdit? edit) {
  if (edit == null || edit.delete) return line;
  return line.copy(quantity: edit.quantity, selected: edit.selected);
}

/// Navbar badge. `GET /api/basket/small` is `{ count, productsIds }`.
class SmallBasket {
  const SmallBasket({this.count = 0, this.productIds = const [], this.notice});

  final int count;
  final List<int> productIds;
  final String? notice;

  SmallBasket copy({String? notice}) {
    return SmallBasket(count: count, productIds: productIds, notice: notice);
  }
}

/// [ids] are the card's product id and its size offer ids.
bool basketHasAny(List<int> cart, Iterable<int?> ids) {
  if (cart.isEmpty) return false;
  for (final id in ids) {
    if (id != null && cart.contains(id)) return true;
  }
  return false;
}

SmallBasket readSmallBasket(Object? data) {
  if (data is! Map) return const SmallBasket();
  final raw = data['productsIds'];
  final ids = <int>[];
  if (raw is List) {
    for (final item in raw) {
      final id = readInt(item);
      if (id != null) ids.add(id);
    }
  }
  return SmallBasket(
    count: readInt(data['count']) ?? ids.length,
    productIds: ids,
  );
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
    sum: readInt(basket['sum']),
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
  final basketId = readInt(item['basketId']);
  final productId = readInt(item['productId']);
  if (basketId == null || productId == null) return null;
  final info = item['additionalInfo'];
  final extra = info is Map ? info : const {};
  return BasketLine(
    basketId: basketId,
    productId: productId,
    name: item['name'] is String ? item['name'] as String : '',
    picture: item['picture'] is String ? item['picture'] as String : '',
    price: readInt(item['price']) ?? 0,
    basePrice: readInt(item['basePrice']) ?? readInt(item['price']) ?? 0,
    quantity: readInt(item['quantity']) ?? 1,
    canBuy: item['canBuy'] != false,
    article: extra['artnumber'] is String ? extra['artnumber'] as String : '',
    size: extra['size'] is String ? extra['size'] as String : '',
    color: extra['color'] is String ? extra['color'] as String : '',
    limit: readInt(extra['limit']),
    code: productCode(item['link']),
    selected: item.containsKey('selected')
        ? item['selected'] == true
        : item.containsKey('delay')
        ? item['delay'] != true
        : true,
    selectionKnown: item.containsKey('selected') || item.containsKey('delay'),
  );
}

/// The sync body we get today often omits the checkbox. Keep the one on screen.
BasketView adoptSelection(BasketView next, BasketView? previous) {
  if (previous == null || next.lines.every((line) => line.selectionKnown)) {
    return next;
  }
  final previousById = {
    for (final line in previous.lines) line.basketId: line.selected,
  };
  final lines = [
    for (final line in next.lines)
      line.selectionKnown
          ? line
          : line.copy(selected: previousById[line.basketId] ?? line.selected),
  ];
  var sum = 0;
  for (final line in lines) {
    if (line.selected && line.canBuy) sum += line.price * line.quantity;
  }
  return BasketView(
    lines: lines,
    sum: sum,
    promoCode: next.promoCode,
    promoApplied: next.promoApplied,
    promoError: next.promoError,
    notice: next.notice,
  );
}

/// `link` is a product path. The catalog call wants its last segment.
String? productCode(Object? link) {
  if (link is! String || link.isEmpty) return null;
  final path = Uri.tryParse(link)?.path ?? link;
  final parts = path.split('/').where((part) => part.isNotEmpty);
  if (parts.isEmpty) return null;
  return parts.last;
}
