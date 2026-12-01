import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/features/product/product_info.dart';

void main() {
  test('city catalog keeps rows the generated model rejects', () {
    final cities = citiesFromJson([
      {
        'id': 216,
        'name': 'Москва и область',
        'locationName': 'Москва',
        'fias': '0c5b2444-70a0-4932-980c-b4dc0d3f02b5',
        'additionalInfo': {
          'code': 'moskva-i-oblast',
          'related_locations': ['172', '118'],
        },
      },
      {
        'id': 136,
        'name': 'Истра',
        'locationName': 'Истра',
        'additionalInfo': {'code': null, 'related_locations': <String>[]},
      },
      {
        'id': 1,
        'name': 'Москва и область',
        'locationName': 'Москва',
        'region': 'Московская область',
        'additionalInfo': null,
      },
    ]);

    expect(cities, hasLength(3));
    expect(cities.first.fias, '0c5b2444-70a0-4932-980c-b4dc0d3f02b5');
    expect(cities[1].fias, isNull);
    expect(cities.last.id, 1);
  });

  test('city search starts at three characters', () {
    expect(citySearchQuery('мо'), isNull);
    expect(citySearchQuery('  аб '), isNull);
    expect(citySearchQuery('Моск'), 'Моск');
  });

  test('no saved city stays Moscow', () async {
    final session = ApiSession.memory();
    await session.restoreCity();
    expect(session.locationId, 216);
    expect(session.locationName, 'Москва и область');
    expect(session.locationChosen, isFalse);
  });

  test('a chosen city is still there on the next launch', () async {
    final session = ApiSession.memory();
    final container = ProviderContainer(
      overrides: [apiSessionProvider.overrideWithValue(session)],
    );
    addTearDown(container.dispose);

    container
        .read(cityProvider.notifier)
        .select(id: 136, name: 'Истра', fias: 'istra');
    expect(container.read(cityProvider).name, 'Истра');

    session.locationId = 216;
    session.locationName = 'Москва и область';
    session.locationFiasId = null;
    session.locationChosen = false;
    await session.restoreCity();

    final next = ProviderContainer(
      overrides: [apiSessionProvider.overrideWithValue(session)],
    );
    addTearDown(next.dispose);
    final city = next.read(cityProvider);
    expect(city.id, 136);
    expect(city.name, 'Истра');
    expect(city.fias, 'istra');
    expect(city.chosen, isTrue);
  });
}
