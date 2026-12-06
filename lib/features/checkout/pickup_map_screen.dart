import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';

import '../../app_config.dart';
import '../../core/api/api_error.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../web_pages.dart';
import 'pickup_points.dart';

/// Map first, list second. A suggestion moves the camera. A list row selects.
class PickupMapPage extends StatefulWidget {
  const PickupMapPage({
    super.key,
    required this.load,
    required this.store,
    this.showMap = true,
    this.origin,
  });

  final Future<List<PickupGroup>> Function() load;
  final bool store;

  /// Tests and a missing MapKit key leave the map pane as a message.
  final bool showMap;

  /// Point distances in the list are measured from here until GPS arrives.
  final Point? origin;

  @override
  State<PickupMapPage> createState() => _PickupMapPageState();
}

class _PickupMapPageState extends State<PickupMapPage> {
  final _search = TextEditingController();
  final _icons = <int, Future<Uint8List>>{};
  List<PickupGroup> _groups = const [];
  List<PickupPlace> _visible = const [];
  List<PickupPlace> _byStock = const [];
  Set<String> _brands = const {};
  List<PickupPlace> _card = const [];
  var _cardIndex = 0;
  var _mapPane = true;
  var _fitting = false;
  var _canFit = false;
  var _loading = true;
  var _query = '';
  String? _error;
  String? _hint;
  YandexMapController? _map;
  ClusterizedPlacemarkCollection? _collection;
  Point? _here;

  bool get _showMap => widget.showMap && AppConfig.yandexMapApiKey.isNotEmpty;

  /// Call inside `setState` after `_groups`, `_fitting` or `_brands` change.
  /// A card may show a point the filters just hid, so it closes.
  void _refresh() {
    _visible = visiblePlaces(_groups, fittingOnly: _fitting, brands: _brands);
    _byStock = byStock(_visible);
    _card = const [];
  }

  List<PickupGroup> get _chipGroups => [
    for (final group in _groups)
      if (!_fitting || group.services.contains('fitting')) group,
  ];

  @override
  void initState() {
    super.initState();
    _here = widget.origin;
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final groups = await widget.load();
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _loading = false;
        _canFit =
            !widget.store &&
            groups.any((group) => group.services.contains('fitting'));
        _fitting = _canFit;
        _brands = const {};
        _refresh();
      });
      _rebuildMarkers();
      await _fit(_visible);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is ApiException ? error.message : AppText.requestFailed;
      });
    }
  }

  void _rebuildMarkers() {
    if (!_showMap) return;
    final places = [
      for (final place in _visible)
        if (place.onMap) place,
    ];
    setState(() {
      _collection = ClusterizedPlacemarkCollection(
        mapId: const MapObjectId('points'),
        radius: 56,
        minZoom: 15,
        onClusterAdded: (self, cluster) async {
          final bytes = await (_icons[cluster.size] ??= _clusterBytes(
            cluster.size,
          ));
          return cluster.copyWith(
            appearance: cluster.appearance.copyWith(
              opacity: 1,
              icon: _pinIcon(bytes),
            ),
          );
        },
        onClusterTap: (self, cluster) {
          final ids = cluster.placemarks
              .map((mark) => mark.mapId.value)
              .toSet();
          final group = [
            for (final place in places)
              if (ids.contains('p-${place.id}')) place,
          ];
          if (group.isEmpty) return;
          if (sameSpot(group)) {
            setState(() {
              _card = group;
              _cardIndex = 0;
            });
            return;
          }
          if (_card.isNotEmpty) setState(() => _card = const []);
          _spread(group);
        },
        placemarks: [for (final place in places) _pin(place)],
      );
    });
  }

  PlacemarkMapObject _pin(PickupPlace place) {
    return PlacemarkMapObject(
      mapId: MapObjectId('p-${place.id}'),
      point: Point(latitude: place.latitude, longitude: place.longitude),
      opacity: 1,
      consumeTapEvents: true,
      onTap: (self, point) {
        setState(() {
          _card = [place];
          _cardIndex = 0;
        });
        _fit([place], zoom: 17);
      },
      icon: _assetPin(markerAsset(place.iconBrand)),
    );
  }

  void _focus(PickupPlace place) {
    _search.clear();
    setState(() {
      _query = '';
      _mapPane = true;
      _card = [place];
      _cardIndex = 0;
    });
    _fit([place], zoom: 16);
  }

  Future<void> _spread(List<PickupPlace> places) async {
    final map = _map;
    if (map == null || places.isEmpty) return;
    final camera = await map.getCameraPosition();
    if (!mounted) return;
    final box = boundsOf(places);
    final latitude = (box.north + box.south) / 2;
    final meters = kmBetween(box.south, box.west, box.north, box.east) * 1000;
    final fit = _zoomToFit(latitude, meters);
    final zoom = math.min(18.0, math.max(camera.zoom + 1, fit));
    await map.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: Point(
            latitude: latitude,
            longitude: (box.east + box.west) / 2,
          ),
          zoom: zoom,
        ),
      ),
      animation: const MapAnimation(duration: 0.35),
    );
  }

  Future<void> _fit(List<PickupPlace> places, {double? zoom}) async {
    final map = _map;
    final located = [
      for (final place in places)
        if (place.onMap) place,
    ];
    if (map == null || located.isEmpty) return;
    final animation = const MapAnimation(duration: 0.35);
    if (located.length == 1) {
      await map.moveCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: Point(
              latitude: located.first.latitude,
              longitude: located.first.longitude,
            ),
            zoom: zoom ?? 16,
          ),
        ),
        animation: animation,
      );
      return;
    }
    final box = boundsOf(located);
    final north = box.north == box.south ? box.north + 0.02 : box.north;
    final east = box.east == box.west ? box.east + 0.02 : box.east;
    await map.moveCamera(
      CameraUpdate.newGeometry(
        Geometry.fromBoundingBox(
          BoundingBox(
            northEast: Point(latitude: north, longitude: east),
            southWest: Point(latitude: box.south, longitude: box.west),
          ),
        ),
      ),
      animation: animation,
    );
  }

  void _toggleBrand(String name) {
    final next = {..._brands};
    if (!next.add(name)) next.remove(name);
    setState(() {
      _brands = next;
      _refresh();
    });
    _rebuildMarkers();
    _fit(_visible);
  }

  void _toggleFitting() {
    final next = !_fitting;
    final allowed = {
      for (final group in _groups)
        if (!next || group.services.contains('fitting')) group.name,
    };
    setState(() {
      _fitting = next;
      _brands = _brands.where(allowed.contains).toSet();
      _refresh();
    });
    _rebuildMarkers();
    _fit(_visible);
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = searchPlaces(_visible, _query);
    return Material(
      color: AppColors.backgroundBase,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
            child: _Search(
              controller: _search,
              onBack: () => Navigator.of(context).pop(),
              onChanged: (value) => setState(() => _query = value),
              onClear: () {
                _search.clear();
                setState(() => _query = '');
              },
            ),
          ),
          if (suggestions.isNotEmpty)
            _Suggestions(query: _query, places: suggestions, onPick: _focus),
          _Tabs(
            map: _mapPane,
            onMap: () => setState(() => _mapPane = true),
            onList: () => setState(() => _mapPane = false),
          ),
          Expanded(
            child: _loading
                ? const Center(child: AppLoader())
                : _error != null
                ? AppErrorState(message: _error!, onRetry: _load)
                // The list covers the map: a native map killed on every tab
                // switch loses its camera and cannot take a `_focus` fit.
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      _mapBody(),
                      if (!_mapPane)
                        Positioned.fill(
                          child: ColoredBox(
                            color: AppColors.backgroundBase,
                            child: _listBody(),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _mapBody() {
    final collection = _collection;
    return Stack(
      children: [
        if (_showMap)
          Positioned.fill(
            child: YandexMap(
              mapObjects: [?collection],
              onMapCreated: (controller) {
                _map = controller;
                _fit(_visible);
                _trackLocation();
              },
              onUserLocationAdded: (view) async {
                final here = view.pin.point;
                if (mounted) setState(() => _here = here);
                return view;
              },
              onMapTap: (point) {
                if (_card.isEmpty) return;
                setState(() => _card = const []);
              },
            ),
          )
        else
          const Positioned.fill(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.s24),
                child: Text(
                  AppText.mapKeyMissing,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.textM,
                ),
              ),
            ),
          ),
        // Controls and card are not built under the list, so they cannot be tapped.
        if (_mapPane) ...[
          Positioned(
            left: AppSpacing.s8,
            right: AppSpacing.s8,
            top: AppSpacing.s8,
            child: _Filters(
              fitting: _fitting,
              showFitting: _canFit,
              groups: _chipGroups,
              brands: _brands,
              onFitting: _toggleFitting,
              onBrand: _toggleBrand,
            ),
          ),
          if (_showMap)
            Positioned(
              right: AppSpacing.s8,
              top: 120,
              child: Column(
                children: [
                  _Zoom(
                    label: '+',
                    onTap: () => _map?.moveCamera(CameraUpdate.zoomIn()),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  _Zoom(
                    label: '−',
                    onTap: () => _map?.moveCamera(CameraUpdate.zoomOut()),
                  ),
                ],
              ),
            ),
          if (_card.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _Card(
                places: _card,
                index: _cardIndex,
                store: widget.store,
                hint: _hint,
                onHint: (id) => setState(() => _hint = _hint == id ? null : id),
                onIndex: (index) {
                  setState(() => _cardIndex = index);
                  _fit([_card[index]], zoom: 16);
                },
                onSelect: (place) => Navigator.of(context).pop(place),
              ),
            ),
        ],
      ],
    );
  }

  String? _km(PickupPlace place) {
    final here = _here;
    if (here == null || !place.onMap) return null;
    return kmLabel(
      kmBetween(here.latitude, here.longitude, place.latitude, place.longitude),
    );
  }

  Future<void> _trackLocation() async {
    if (!await _allowLocation() || !mounted) return;
    await _map?.toggleUserLayer(
      visible: true,
      headingEnabled: false,
      autoZoomEnabled: false,
    );
  }

  Widget _listBody() {
    final places = _byStock;
    return Column(
      children: [
        _Filters(
          fitting: _fitting,
          inline: true,
          showFitting: _canFit,
          groups: _chipGroups,
          brands: _brands,
          onFitting: _toggleFitting,
          onBrand: _toggleBrand,
        ),
        Expanded(
          child: places.isEmpty
              ? Center(
                  child: Text(
                    widget.store ? AppText.noStores : AppText.noPoints,
                    style: AppTextStyles.textM,
                  ),
                )
              : ListView.builder(
                  key: const Key('pickup-list'),
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: places.length,
                  itemBuilder: (context, index) {
                    final place = places[index];
                    return _Row(
                      key: Key('place-${place.id}'),
                      place: place,
                      distance: _km(place),
                      store: widget.store,
                      hint: _hint,
                      onHint: (id) =>
                          setState(() => _hint = _hint == id ? null : id),
                      onTap: () => Navigator.of(context).pop(place),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({
    required this.controller,
    required this.onBack,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onBack;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s8,
        AppSpacing.s8,
        AppSpacing.s16,
        AppSpacing.s8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: SvgPicture.asset(
              'assets/icons/product_back.svg',
              width: AppSpacing.s24,
              height: AppSpacing.s24,
            ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.controlBorder),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.search,
                    size: AppSpacing.s16,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: TextField(
                      key: const Key('pickup-search'),
                      controller: controller,
                      onChanged: onChanged,
                      style: AppTextStyles.textS,
                      cursorColor: AppColors.textPrimary,
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: AppText.pointSearch,
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: AppSpacing.s12,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (controller.text.isNotEmpty)
                    IconButton(
                      onPressed: onClear,
                      icon: const Icon(Icons.close, size: AppSpacing.s16),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.query,
    required this.places,
    required this.onPick,
  });

  final String query;
  final List<PickupPlace> places;
  final ValueChanged<PickupPlace> onPick;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 320),
      child: Material(
        color: AppColors.backgroundBase,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: places.length,
          itemBuilder: (context, index) {
            final place = places[index];
            return InkWell(
              key: Key('suggest-${place.id}'),
              onTap: () => onPick(place),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s8,
                ),
                child: _Match(text: place.name, query: query),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Match extends StatelessWidget {
  const _Match({required this.text, required this.query});

  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final needle = query.trim();
    final start = text.toLowerCase().indexOf(needle.toLowerCase());
    if (needle.isEmpty || start < 0) {
      return Text(text, style: AppTextStyles.textM);
    }
    final end = start + needle.length;
    return Text.rich(
      TextSpan(
        style: AppTextStyles.textM,
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: text.substring(start, end),
            style: const TextStyle(fontVariations: [FontVariation.weight(600)]),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.map, required this.onMap, required this.onList});

  final bool map;
  final VoidCallback onMap;
  final VoidCallback onList;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Tab(label: AppText.mapTab, selected: map, onTap: onMap),
        _Tab(label: AppText.listTab, selected: !map, onTap: onList),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        key: Key('pane-$label'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.controlBorder,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
            child: Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTextStyles.textS,
            ),
          ),
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.fitting,
    required this.showFitting,
    required this.groups,
    required this.brands,
    required this.onFitting,
    required this.onBrand,
    this.inline = false,
  });

  final bool fitting;
  final bool showFitting;
  final bool inline;
  final List<PickupGroup> groups;
  final Set<String> brands;
  final VoidCallback onFitting;
  final ValueChanged<String> onBrand;

  @override
  Widget build(BuildContext context) {
    if (!showFitting && groups.length < 2) return const SizedBox.shrink();
    if (inline) return _bar();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showFitting)
          GestureDetector(
            onTap: onFitting,
            behavior: HitTestBehavior.opaque,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.backgroundBase,
                boxShadow: AppShadows.top,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Tumbler(on: fitting),
                    const SizedBox(width: AppSpacing.s8),
                    Text(
                      AppText.withFitting.toUpperCase(),
                      style: AppTextStyles.textS,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (groups.length > 1) ...[
          const SizedBox(height: AppSpacing.s4),
          SizedBox(height: 32, child: _chips(bordered: false)),
        ],
      ],
    );
  }

  Widget _bar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s12,
        AppSpacing.s20,
        0,
      ),
      child: Row(
        children: [
          if (showFitting)
            GestureDetector(
              onTap: onFitting,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Tumbler(on: fitting),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    AppText.withFitting.toUpperCase(),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          if (showFitting && groups.length > 1)
            const SizedBox(width: AppSpacing.s8),
          if (groups.length > 1)
            Expanded(
              child: SizedBox(height: 26, child: _chips(bordered: true)),
            ),
        ],
      ),
    );
  }

  Widget _chips({required bool bordered}) {
    return ListView.separated(
      key: const Key('pickup-brands'),
      scrollDirection: Axis.horizontal,
      itemCount: groups.length,
      separatorBuilder: (context, index) =>
          const SizedBox(width: AppSpacing.s4),
      itemBuilder: (context, index) {
        final name = groups[index].name;
        final on = brands.contains(name);
        return GestureDetector(
          key: Key('brand-$name'),
          onTap: () => onBrand(name),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: on ? AppColors.controlPrimary : AppColors.backgroundBase,
              border: bordered
                  ? Border.all(
                      color: on
                          ? AppColors.controlPrimary
                          : AppColors.controlBorder,
                    )
                  : null,
              boxShadow: bordered ? null : AppShadows.top,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: bordered ? AppSpacing.s4 : AppSpacing.s8,
              ),
              child: Text(
                name.toUpperCase(),
                style: AppTextStyles.textS.copyWith(
                  color: on ? AppColors.textInversion : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Tumbler extends StatelessWidget {
  const _Tumbler({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 30,
      height: AppSpacing.s16,
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: on ? AppColors.controlPrimary : AppColors.textSecondary,
        borderRadius: BorderRadius.circular(AppRadius.tabBar),
      ),
      child: Container(
        width: AppSpacing.s16,
        height: AppSpacing.s12,
        decoration: BoxDecoration(
          color: AppColors.backgroundBase,
          borderRadius: BorderRadius.circular(AppRadius.tabBar),
        ),
      ),
    );
  }
}

class _Zoom extends StatelessWidget {
  const _Zoom({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.backgroundBase,
          boxShadow: AppShadows.top,
        ),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(child: Text(label, style: AppTextStyles.h2)),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.places,
    required this.index,
    required this.store,
    required this.hint,
    required this.onHint,
    required this.onIndex,
    required this.onSelect,
  });

  final List<PickupPlace> places;
  final int index;
  final bool store;
  final String? hint;
  final ValueChanged<String> onHint;
  final ValueChanged<int> onIndex;
  final ValueChanged<PickupPlace> onSelect;

  @override
  Widget build(BuildContext context) {
    final place = places[index];
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.backgroundBase,
        boxShadow: AppShadows.top,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s12,
          AppSpacing.s16,
          AppSpacing.s12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (places.length > 1)
              SizedBox(
                height: 28,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: places.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: AppSpacing.s4),
                  itemBuilder: (context, item) {
                    final on = item == index;
                    return GestureDetector(
                      key: Key('cluster-$item'),
                      onTap: () => onIndex(item),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: on
                              ? AppColors.controlPrimary
                              : AppColors.backgroundBase,
                          border: Border.all(
                            color: on
                                ? AppColors.controlPrimary
                                : AppColors.controlBorder,
                          ),
                        ),
                        child: SizedBox(
                          width: 50,
                          child: Center(
                            child: Text(
                              '${item + 1}',
                              style: AppTextStyles.textS.copyWith(
                                color: on
                                    ? AppColors.textInversion
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.28,
              ),
              child: SingleChildScrollView(
                child: _Details(
                  place: place,
                  store: store,
                  hint: hint,
                  onHint: onHint,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            AppButton(
              key: const Key('pickup-select'),
              label: AppText.selectPlace,
              expand: true,
              onPressed: () => onSelect(place),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.place,
    required this.store,
    required this.hint,
    required this.onHint,
    required this.onTap,
    this.distance,
  });

  final PickupPlace place;
  final String? distance;
  final bool store;
  final String? hint;
  final ValueChanged<String> onHint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.controlBorder)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s16,
          ),
          child: store
              ? _Details(place: place, store: store, hint: hint, onHint: onHint)
              : _PvzLines(place: place, distance: distance),
        ),
      ),
    );
  }
}

/// Title, distance, metro, address, hours, payment. Same with fitting on or off.
class _PvzLines extends StatelessWidget {
  const _PvzLines({required this.place, this.distance});

  final PickupPlace place;
  final String? distance;

  @override
  Widget build(BuildContext context) {
    final secondary = AppTextStyles.textM.copyWith(
      color: AppColors.textSecondary,
    );
    final away = distance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                place.slotTitle(store: false).toUpperCase(),
                style: AppTextStyles.textM,
              ),
            ),
            if (away != null) ...[
              const SizedBox(width: AppSpacing.s8),
              Text(away, style: secondary),
            ],
          ],
        ),
        if (place.metro != null) _Metro(place),
        if (place.address.isNotEmpty) Text(place.address, style: secondary),
        if (place.hours != null) Text(place.hours!, style: secondary),
        if (place.payments != null)
          Text('${AppText.payMethod}${place.payments}', style: secondary),
      ],
    );
  }
}

class _Metro extends StatelessWidget {
  const _Metro(this.place);

  final PickupPlace place;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: AppSpacing.s8,
          height: AppSpacing.s8,
          decoration: BoxDecoration(
            color: _color(place.metroColor),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.s4),
        Expanded(child: Text(place.metro!, style: AppTextStyles.textM)),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.place,
    required this.store,
    required this.hint,
    required this.onHint,
  });

  final PickupPlace place;
  final bool store;
  final String? hint;
  final ValueChanged<String> onHint;

  @override
  Widget build(BuildContext context) {
    final date = place.shipmentCode == 'omni2' ? place.dateLabel : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(place.name.toUpperCase(), style: _medium),
        if (place.metro != null) ...[
          const SizedBox(height: AppSpacing.s4),
          _Metro(place),
        ],
        if (place.address.isNotEmpty)
          Text(place.address, style: AppTextStyles.textM),
        if (place.hours != null)
          Text(
            place.hours!,
            style: AppTextStyles.textM.copyWith(color: AppColors.textSecondary),
          ),
        if (date != null)
          Text(
            '${AppText.expectedDate}$date',
            style: AppTextStyles.textM.copyWith(color: AppColors.textSecondary),
          ),
        if (place.availability.isNotEmpty)
          Text(place.availability, style: AppTextStyles.textM),
        if (place.payments != null)
          Text(
            '${AppText.payMethod}${place.payments}',
            style: AppTextStyles.textM.copyWith(color: AppColors.textSecondary),
          ),
        if (store && place.products.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final product in place.products)
                if (product.image.isNotEmpty)
                  _Product(
                    product: product,
                    hinted: hint == product.id,
                    onHint: () => onHint(product.id),
                  ),
            ],
          ),
          if (hint != null && place.products.any((item) => item.id == hint))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s4),
              child: Text(AppText.lastItem, style: AppTextStyles.textS),
            ),
        ],
      ],
    );
  }
}

class _Product extends StatelessWidget {
  const _Product({
    required this.product,
    required this.hinted,
    required this.onHint,
  });

  final PickupProduct product;
  final bool hinted;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 64,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: product.available ? 1 : 0.1,
            child: Image.network(
              product.image,
              cacheWidth: (48 * MediaQuery.devicePixelRatioOf(context)).round(),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) =>
                  const ColoredBox(color: AppColors.backgroundSecondary),
            ),
          ),
          if (product.lastOne)
            Positioned(
              top: 2,
              right: 2,
              child: GestureDetector(
                onTap: onHint,
                child: Container(
                  width: AppSpacing.s16,
                  height: AppSpacing.s16,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: hinted
                        ? AppColors.controlPrimary
                        : AppColors.backgroundBase,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.textPrimary),
                  ),
                  child: Text(
                    'i',
                    style: AppTextStyles.textS.copyWith(
                      fontSize: 10,
                      color: hinted
                          ? AppColors.textInversion
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Source pins are 24 px. MapKit draws bitmap pixels as-is, so scale on the GPU.
const _pinScale = 4.0;

PlacemarkIcon _assetPin(String asset) {
  return PlacemarkIcon.single(
    PlacemarkIconStyle(
      image: BitmapDescriptor.fromAssetImage(asset),
      scale: _pinScale,
      anchor: const Offset(0.5, 1),
    ),
  );
}

PlacemarkIcon _pinIcon(Uint8List bytes) {
  return PlacemarkIcon.single(
    PlacemarkIconStyle(
      image: BitmapDescriptor.fromBytes(bytes),
      scale: 1,
      anchor: const Offset(0.5, 1),
    ),
  );
}

Future<Uint8List> _clusterBytes(int count) async {
  const size = 24 * _pinScale;
  final data = await rootBundle.load('assets/icons/map/marker-cluster.png');
  final codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(),
    targetWidth: size.toInt(),
  );
  final frame = await codec.getNextFrame();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawImage(frame.image, Offset.zero, Paint());
  frame.image.dispose();
  final label = '$count';
  final painter = TextPainter(
    text: TextSpan(
      text: label,
      style: TextStyle(
        color: AppColors.textInversion,
        fontSize: label.length > 2 ? 28 : 34,
        fontFamily: AppTextStyles.family,
        fontVariations: const [FontVariation.weight(700)],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(
    canvas,
    Offset((size - painter.width) / 2, size * 0.34 - painter.height / 2),
  );
  final image = await recorder.endRecording().toImage(
    size.toInt(),
    size.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// Zoom that fits [meters] across most of a phone screen.
double _zoomToFit(double latitude, double meters) {
  const pixels = 280.0;
  final span = math.max(meters, 1.0);
  final cos = math.cos(latitude * math.pi / 180).abs().clamp(0.01, 1.0);
  final zoom = math.log(156543.03392 * cos * pixels / span) / math.ln2;
  return zoom.clamp(2, 18);
}

const _locationChannel = MethodChannel('idol/location');

Future<bool> _allowLocation() async {
  if (defaultTargetPlatform != TargetPlatform.android) return true;
  try {
    final ok = await _locationChannel.invokeMethod<bool>('ensure');
    return ok == true;
  } on Object {
    return false;
  }
}

Color _color(String? raw) {
  if (raw == null) return AppColors.textSecondary;
  var hex = raw.replaceFirst('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  final value = int.tryParse(hex, radix: 16);
  if (value == null) return AppColors.textSecondary;
  return Color(value);
}

const _medium = TextStyle(
  fontFamily: AppTextStyles.family,
  fontSize: 14,
  height: 18 / 14,
  fontVariations: [FontVariation.weight(500)],
  color: AppColors.textPrimary,
);
