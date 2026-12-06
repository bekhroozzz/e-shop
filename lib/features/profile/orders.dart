import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../web_pages.dart';

final ordersProvider =
    AsyncNotifierProvider.autoDispose<OrdersController, OrdersState>(
      OrdersController.new,
      retry: (count, error) => null,
    );

class OrdersController extends AsyncNotifier<OrdersState> {
  var _ticket = 0;

  @override
  Future<OrdersState> build() async {
    final page = await loadOrders(ref.watch(dioProvider), onlineTab, 1);
    return OrdersState.from(page);
  }

  Future<void> open(String tab) async {
    final current = state.value;
    if (current == null || current.loading || current.tab == tab) return;
    final ticket = ++_ticket;
    state = AsyncData(
      current.copy(tab: tab, orders: const [], loading: true, clearError: true),
    );
    await _replace(ticket, tab, current.tabs);
  }

  Future<void> reload() async {
    final current = state.value;
    final tab = current?.tab ?? onlineTab;
    final ticket = ++_ticket;
    if (current != null && current.orders.isEmpty) {
      state = AsyncData(current.copy(loading: true, clearError: true));
    }
    await _replace(ticket, tab, current?.tabs ?? const []);
  }

  Future<void> more() async {
    final current = state.value;
    if (current == null ||
        current.loading ||
        current.loadingMore ||
        !current.hasMore) {
      return;
    }
    final ticket = _ticket;
    state = AsyncData(current.copy(loadingMore: true));
    try {
      final page = await loadOrders(
        ref.read(dioProvider),
        current.tab,
        current.page + 1,
      );
      if (!ref.mounted || ticket != _ticket) return;
      final latest = state.value;
      if (latest == null || latest.tab != current.tab) return;
      if (page.page <= current.page || page.orders.isEmpty) {
        state = AsyncData(latest.copy(loadingMore: false, pages: latest.page));
        return;
      }
      state = AsyncData(
        latest.copy(
          orders: [...latest.orders, ...page.orders],
          page: page.page,
          pages: page.pages,
          tabs: page.tabs.isEmpty ? latest.tabs : page.tabs,
          loadingMore: false,
        ),
      );
    } on Object {
      if (!ref.mounted || ticket != _ticket) return;
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(latest.copy(loadingMore: false, pages: latest.page));
    }
  }

  Future<void> _replace(int ticket, String tab, List<OrderTab> tabs) async {
    try {
      final page = await loadOrders(ref.read(dioProvider), tab, 1);
      if (!ref.mounted || ticket != _ticket) return;
      state = AsyncData(
        OrdersState.from(page, tabs: page.tabs.isEmpty ? tabs : page.tabs),
      );
    } on Object catch (error) {
      if (!ref.mounted || ticket != _ticket) return;
      final latest = state.value;
      if (latest != null && latest.orders.isNotEmpty) {
        state = AsyncData(
          latest.copy(loading: false, loadingMore: false, clearError: true),
        );
        return;
      }
      state = AsyncData(
        (latest ?? OrdersState(tab: tab, tabs: tabs)).copy(
          loading: false,
          loadingMore: false,
          error: error is ApiException ? error.message : AppText.requestFailed,
        ),
      );
    }
  }
}

const onlineTab = 'online';
const storeTab = 'offline';

class OrdersState {
  const OrdersState({
    this.tab = onlineTab,
    this.tabs = const [],
    this.orders = const [],
    this.page = 1,
    this.pages = 1,
    this.loading = false,
    this.loadingMore = false,
    this.error,
  });

  factory OrdersState.from(OrdersPage page, {List<OrderTab>? tabs}) {
    return OrdersState(
      tab: page.tab,
      tabs: tabs ?? page.tabs,
      orders: page.orders,
      page: page.page,
      pages: page.pages,
    );
  }

  final String tab;
  final List<OrderTab> tabs;
  final List<OrderCard> orders;
  final int page;
  final int pages;
  final bool loading;
  final bool loadingMore;
  final String? error;

  bool get hasMore => page < pages;

  OrdersState copy({
    String? tab,
    List<OrderTab>? tabs,
    List<OrderCard>? orders,
    int? page,
    int? pages,
    bool? loading,
    bool? loadingMore,
    String? error,
    bool clearError = false,
  }) {
    return OrdersState(
      tab: tab ?? this.tab,
      tabs: tabs ?? this.tabs,
      orders: orders ?? this.orders,
      page: page ?? this.page,
      pages: pages ?? this.pages,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class OrdersPage {
  const OrdersPage({
    required this.tab,
    required this.tabs,
    required this.orders,
    required this.page,
    required this.pages,
  });

  final String tab;
  final List<OrderTab> tabs;
  final List<OrderCard> orders;
  final int page;
  final int pages;
}

class OrderTab {
  const OrderTab(this.key, this.name);

  final String key;
  final String name;
}

class OrderCard {
  const OrderCard({
    required this.id,
    required this.accountNumber,
    required this.online,
    required this.statusName,
    required this.totalPrice,
    required this.dateLabel,
    required this.giftCard,
    required this.paymentLink,
    required this.items,
  });

  final int id;
  final String accountNumber;
  final bool online;
  final String statusName;
  final int totalPrice;
  final String? dateLabel;
  final bool giftCard;
  final String? paymentLink;
  final List<OrderThumb> items;
}

class OrderThumb {
  const OrderThumb({required this.pictureUrl, required this.faded});

  final String? pictureUrl;
  final bool faded;
}

Future<OrdersPage> loadOrders(Dio dio, String tab, int page) async {
  try {
    final response = await dio.get<Object>(
      '/api/account/orders',
      queryParameters: {'page': page, 'tab': tab},
    );
    return readOrders(response.data, tab: tab);
  } on DioException catch (error) {
    final parsed = error.error;
    if (parsed is ApiException) throw parsed;
    throw const ApiException(AppText.requestFailed);
  }
}

OrdersPage readOrders(Object? data, {required String tab}) {
  if (data is! Map) throw const ApiException(AppText.requestFailed);
  final orders = <OrderCard>[];
  final rawOrders = data['orders'];
  if (rawOrders is List) {
    for (final item in rawOrders) {
      if (item is Map) orders.add(_order(item));
    }
  }
  final pagination = data['pagination'];
  final tabs = <OrderTab>[];
  final rawTabs = data['tabsList'];
  if (rawTabs is Map) {
    for (final entry in rawTabs.entries) {
      final name = _text(entry.value);
      if (name == null) continue;
      tabs.add(OrderTab(entry.key.toString(), name));
    }
  }
  return OrdersPage(
    tab: tab,
    tabs: tabs,
    orders: orders,
    page: pagination is Map ? _int(pagination['current']) ?? 1 : 1,
    pages: pagination is Map ? _int(pagination['pages']) ?? 1 : 1,
  );
}

OrderCard _order(Map<dynamic, dynamic> json) {
  final items = <OrderThumb>[];
  final rawItems = json['items'];
  if (rawItems is List) {
    for (final item in rawItems) {
      if (item is! Map) continue;
      items.add(
        OrderThumb(
          pictureUrl: _text(item['pictureUrl']),
          faded: _faded(item['status']),
        ),
      );
    }
  }
  return OrderCard(
    id: _int(json['id']) ?? 0,
    accountNumber: _text(json['accountNumber']) ?? '',
    online: json['online'] == true,
    statusName: _text(json['statusName']) ?? '',
    totalPrice: _int(json['totalPrice']) ?? 0,
    dateLabel: formatOrderDate(_text(json['dateCreated'])),
    giftCard: json['giftCardData'] != null,
    paymentLink: _text(json['paymentLink']),
    items: items,
  );
}

/// Statuses the site draws at 40% opacity. Match is the whole status.
bool _faded(Object? status) {
  const faded = {
    'возврат',
    'не выкуплен',
    'нет в наличии',
    'отменен',
    'не собран',
  };
  final value = _text(status)?.toLowerCase();
  return value != null && faded.contains(value);
}

/// Groups the number in fours: IDDE-V170-0100-0223.
String dashAccountNumber(String value) {
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    if (i > 0 && i % 4 == 0) buffer.write('-');
    buffer.write(value[i]);
  }
  return buffer.toString();
}

String? formatOrderDate(String? raw) {
  if (raw == null) return null;
  final parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (parsed == null) return raw;
  return '${parsed.day} ${_months[parsed.month - 1]} ${parsed.year}';
}

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return null;
}

const _months = [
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
