import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/generated/catalog/models/catalog_page_response.dart';

void main() {
  test('catalog page parses the saved staging response', () {
    final raw = File('test/fixtures/catalog_page.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, Object?>;
    final page = CatalogPageResponse.fromJson(json);
    final products = page.catalogBody.products;

    expect(products, isNotEmpty);
    final card = products!.first;
    expect(card.linkedProducts, isNotEmpty);
    expect(card.moreColors, isA<int>());
    expect(card.linkedProducts.first.name, isNotEmpty);
    expect(card.linkedProducts.first.images.medium, isNotEmpty);
  });
}
