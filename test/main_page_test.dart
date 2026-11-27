import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/generated/pages/models/main_page_slide.dart';

void main() {
  test('main page parses the saved staging response', () {
    final json =
        jsonDecode(File('test/fixtures/main_page.json').readAsStringSync())
            as Map<String, Object?>;
    final page = MainPageSlide.fromJson(json);
    expect(page.page, 1);
    expect(page.blocks, isNotEmpty);
  });
}
