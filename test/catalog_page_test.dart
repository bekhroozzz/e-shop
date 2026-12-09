import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/generated/catalog/models/catalog_page_response.dart';
import 'package:idol/core/api/generated/catalog/models/product2.dart';
import 'package:idol/features/catalog/catalog_query.dart';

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

  Map<String, Object?> firstCard() {
    final raw = File('test/fixtures/catalog_page.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, Object?>;
    final body = json['catalogBody'] as Map<String, Object?>;
    return (body['products'] as List).first as Map<String, Object?>;
  }

  Map<String, Object?> linkedOf(Map<String, Object?> card) =>
      (card['linkedProducts'] as List).first as Map<String, Object?>;

  test('a card with images: [] parses without a photo', () {
    final card = firstCard();
    linkedOf(card)['images'] = [];

    final cards = readLinkedList([card]);

    expect(cards, hasLength(1));
    expect(productImage(cards.first.linkedProducts.first), isNull);
  });

  Product2 mediaCard(Map<String, Object?> fields) {
    final card = firstCard();
    linkedOf(card)
      ..remove('templateLayout')
      ..addAll(fields);
    return readLinkedList([card]).first.linkedProducts.first;
  }

  test('a list of photo urls is the card image', () {
    final card = mediaCard({
      'images': [
        'https://example.test/a.jpg',
        'https://example.test/b.jpg',
      ],
    });
    expect(productImage(card), 'https://example.test/a.jpg');
  });

  test('fixture card slider starts with the vert image', () {
    final media = catalogCardMedia(
      readLinkedList([firstCard()]).first.linkedProducts.first,
    );

    expect(media.urls[0], contains('_4_01.jpg'));
    expect(media.urls[1], contains('_4_00.jpg'));
    expect(media.video, isNull);
  });

  test('video replaces the photo only when videoFirst is true', () {
    final on = mediaCard({
      'videoFirst': true,
      'video': 'https://cdn.example/a.mp4',
    });
    final off = mediaCard({
      'videoFirst': false,
      'video': 'https://cdn.example/a.mp4',
    });

    expect(catalogCardMedia(on).video, 'https://cdn.example/a.mp4');
    expect(catalogCardMedia(off).video, isNull);
    expect(catalogCardMedia(off).urls, isNotEmpty);
  });

  test('etchings order differs between detailed and compact cards', () {
    final card = mediaCard({
      'images': ['p1', 'p2', 'p3'],
      'etchings': ['e1'],
      'videoFirst': true,
      'video': 'https://cdn.example/a.mp4',
    });

    expect(catalogCardMedia(card).urls, ['p1', 'e1', 'p2', 'p3']);
    final compact = catalogCardMedia(card, compact: true);
    expect(compact.urls.take(2), ['e1', 'p1']);
    expect(compact.video, isNull);
  });

  test('templateLayout with an empty vert_image still parses', () {
    final card = firstCard();
    linkedOf(card)['templateLayout'] = {'vert_image': []};

    expect(readLinkedList([card]), hasLength(1));
  });

  test('a malformed card is skipped, valid ones stay', () {
    final bad = firstCard();
    linkedOf(bad)['name'] = 5;

    final cards = readLinkedList([firstCard(), bad]);

    expect(cards, hasLength(1));
    expect(cards.first.linkedProducts.first.name, isNotEmpty);
  });
}
