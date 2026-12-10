import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../web_pages.dart';

final mailingsProvider =
    AsyncNotifierProvider.autoDispose<MailingsController, List<MailingItem>>(
      MailingsController.new,
      retry: (count, error) => null,
    );

class MailingsController extends AsyncNotifier<List<MailingItem>> {
  var _saving = false;

  @override
  Future<List<MailingItem>> build() => loadMailings(ref.watch(dioProvider));

  Future<void> reload() async {
    try {
      final items = await loadMailings(ref.read(dioProvider));
      if (ref.mounted) state = AsyncData(items);
    } on Object catch (error, stack) {
      if (!ref.mounted || state.value != null) return;
      state = AsyncError(error, stack);
    }
  }

  /// The switch moves at once. A failed save puts the previous list back.
  Future<String?> toggle(int id) async {
    final current = state.value;
    if (current == null || _saving) return null;
    final index = current.indexWhere((item) => item.id == id);
    if (index < 0) return null;
    final active = !current[index].active;
    _saving = true;
    state = AsyncData([
      for (final item in current)
        if (item.id == id) item.copyWith(active: active) else item,
    ]);
    try {
      final saved = await saveMailing(ref.read(dioProvider), id, active);
      if (ref.mounted) state = AsyncData(saved);
      return null;
    } on Object catch (error) {
      if (ref.mounted) state = AsyncData(current);
      return error is ApiException ? error.message : AppText.requestFailed;
    } finally {
      _saving = false;
    }
  }
}

class MailingItem {
  const MailingItem({
    required this.id,
    required this.name,
    required this.typeName,
    required this.active,
  });

  final int id;
  final String name;
  final String typeName;
  final bool active;

  MailingItem copyWith({required bool active}) {
    return MailingItem(id: id, name: name, typeName: typeName, active: active);
  }
}

class MailingGroup {
  const MailingGroup(this.title, this.items);

  final String title;
  final List<MailingItem> items;
}

/// Email, then push, then SMS. Any other `type_name` follows in list order.
List<MailingGroup> groupMailings(List<MailingItem> items) {
  final buckets = <String, List<MailingItem>>{};
  final seen = <String>[];
  for (final item in items) {
    final key = mailingTypeKey(item.typeName);
    final bucket = buckets[key];
    if (bucket == null) {
      buckets[key] = [item];
      seen.add(key);
    } else {
      bucket.add(item);
    }
  }
  const preferred = ['email', 'push', 'sms'];
  final keys = [
    for (final key in preferred)
      if (buckets.containsKey(key)) key,
    for (final key in seen)
      if (!preferred.contains(key)) key,
  ];
  return [
    for (final key in keys)
      MailingGroup(
        mailingSectionTitle(buckets[key]!.first.typeName),
        buckets[key]!,
      ),
  ];
}

String mailingTypeKey(String typeName) {
  final key = typeName.trim().toLowerCase();
  if (key == 'смс' || key == 'sms') return 'sms';
  return key;
}

String mailingSectionTitle(String typeName) {
  return switch (mailingTypeKey(typeName)) {
    'email' => 'Email',
    'push' => 'Push-уведомления',
    'sms' => 'SMS-рассылка',
    _ => typeName.trim(),
  };
}

Future<List<MailingItem>> loadMailings(Dio dio) async {
  try {
    final response = await dio.get<Object>('/api/account/mailing');
    return readMailings(response.data);
  } on DioException catch (error) {
    throw apiFailure(error);
  }
}

Future<List<MailingItem>> saveMailing(Dio dio, int id, bool active) async {
  try {
    final response = await dio.post<Object>(
      '/api/account/mailing',
      data: {
        'mailings': [
          {'id': id, 'active': active},
        ],
      },
    );
    return readMailings(response.data);
  } on DioException catch (error) {
    throw apiFailure(error);
  }
}

List<MailingItem> readMailings(Object? data) {
  if (data is! Map) throw const ApiException(AppText.requestFailed);
  final raw = data['mailings'];
  if (raw is! List) return const [];
  final items = <MailingItem>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final id = readInt(item['id']);
    final name = item['name'];
    final typeName = item['type_name'];
    if (id == null || name is! String || typeName is! String) continue;
    items.add(
      MailingItem(
        id: id,
        name: name,
        typeName: typeName,
        active: item['active'] == true,
      ),
    );
  }
  return items;
}
