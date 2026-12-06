import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/sheet_page.dart';
import '../../web_pages.dart';

void showCities(BuildContext context) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const CitiesPage()));
}

List<CityOption>? _cityCatalog;
Future<List<CityOption>>? _cityCatalogInFlight;

/// One `GET /api/location/cities/` for the process. A failed fetch is dropped.
Future<List<CityOption>> loadCityCatalog(
  Future<List<CityOption>> Function() fetch,
) {
  final ready = _cityCatalog;
  if (ready != null) return Future.value(ready);
  final pending = _cityCatalogInFlight;
  if (pending != null) return pending;

  late final Future<List<CityOption>> future;
  future = fetch().then((list) {
    _cityCatalog = list;
    if (identical(_cityCatalogInFlight, future)) _cityCatalogInFlight = null;
    return list;
  }, onError: (Object error, StackTrace stack) {
    if (identical(_cityCatalogInFlight, future)) _cityCatalogInFlight = null;
    Error.throwWithStackTrace(error, stack);
  });
  _cityCatalogInFlight = future;
  return future;
}

void resetCityCatalog() {
  _cityCatalog = null;
  _cityCatalogInFlight = null;
}

/// `null` keeps the catalog. Three or more characters search by name.
String? citySearchQuery(String raw) {
  final query = raw.trim();
  if (query.length < 3) return null;
  return query;
}

class CityOption {
  const CityOption({
    required this.id,
    required this.name,
    required this.locationName,
    this.fias,
    this.region = '',
  });

  final int id;
  final String name;
  final String locationName;
  final String? fias;
  final String region;
}

/// Live `additionalInfo` is a map with a string array, or null. `City.fromJson` rejects both.
List<CityOption> citiesFromJson(Object? data) {
  if (data is! List) return const [];
  final cities = <CityOption>[];
  for (final item in data) {
    if (item is! Map) continue;
    final id = item['id'];
    final name = item['name'];
    if (id is! num || name is! String || name.isEmpty) continue;
    final place = item['locationName'];
    final fias = item['fias'];
    final region = item['region'];
    cities.add(
      CityOption(
        id: id.toInt(),
        name: name,
        locationName: place is String ? place : '',
        fias: fias is String && fias.isNotEmpty ? fias : null,
        region: region is String ? region : '',
      ),
    );
  }
  return cities;
}

class CitiesPage extends ConsumerStatefulWidget {
  const CitiesPage({super.key});

  @override
  ConsumerState<CitiesPage> createState() => _CitiesPageState();
}

class _CitiesPageState extends ConsumerState<CitiesPage> {
  final _query = TextEditingController();
  Timer? _debounce;
  var _catalog = const <CityOption>[];
  var _shown = const <CityOption>[];
  var _loading = true;
  var _failed = false;
  var _token = 0;

  @override
  void initState() {
    super.initState();
    final cached = _cityCatalog;
    if (cached != null) {
      _catalog = cached;
      _shown = cached;
      _loading = false;
    } else {
      _loadCatalog();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    final query = citySearchQuery(value);
    if (query == null) {
      _token++;
      if (_catalog.isEmpty) {
        _loadCatalog();
        return;
      }
      setState(() {
        _shown = _catalog;
        _failed = false;
        _loading = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _loadSearch(query);
    });
  }

  Future<void> _loadCatalog() async {
    final token = ++_token;
    if (!_loading || _failed) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }
    try {
      final list = await _get(null);
      if (!mounted || token != _token) return;
      setState(() {
        _catalog = list;
        _shown = list;
        _loading = false;
      });
    } on Object {
      if (!mounted || token != _token) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _loadSearch(String query) async {
    final token = ++_token;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final list = await _get(query);
      if (!mounted || token != _token) return;
      setState(() {
        _shown = list;
        _loading = false;
      });
    } on Object {
      if (!mounted || token != _token) return;
      setState(() {
        _shown = const [];
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<List<CityOption>> _get(String? query) {
    if (query == null) {
      final dio = ref.read(dioProvider);
      return loadCityCatalog(() async {
        final response = await dio.get<Object?>('/api/location/cities/');
        return citiesFromJson(response.data);
      });
    }
    return _search(query);
  }

  Future<List<CityOption>> _search(String query) async {
    final response = await ref.read(dioProvider).get<Object?>(
      '/api/location/cities/by-name/',
      queryParameters: {'city': query},
    );
    return citiesFromJson(response.data);
  }

  void _retry() {
    final query = citySearchQuery(_query.text);
    if (query == null) {
      _loadCatalog();
    } else {
      _loadSearch(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(cityProvider).id;
    return SheetPage(
      title: 'Ваш город',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s40,
              AppSpacing.s16,
              AppSpacing.s40,
              0,
            ),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.controlSecondary),
                ),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icons/pin.svg',
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(
                      AppColors.textPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: TextField(
                      controller: _query,
                      onChanged: _onQuery,
                      style: AppTextStyles.textS,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Введите название вашего города',
                        hintStyle: AppTextStyles.textS.copyWith(
                          color: AppColors.textPrimaryDisabled,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: AppLoader())
                : _failed
                ? AppErrorState(message: AppText.requestFailed, onRetry: _retry)
                : ListView.builder(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: _shown.length,
                    itemBuilder: (context, index) {
                      final city = _shown[index];
                      return GestureDetector(
                        onTap: () {
                          ref
                              .read(cityProvider.notifier)
                              .select(
                                id: city.id,
                                name: city.name,
                                fias: city.fias,
                                region: city.region,
                              );
                          Navigator.of(context).pop();
                        },
                        child: ColoredBox(
                          color: city.id == current
                              ? AppColors.loyaltyCard
                              : AppColors.backgroundBase,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s40,
                              vertical: AppSpacing.s8,
                            ),
                            child: Text(city.name, style: AppTextStyles.textS),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
