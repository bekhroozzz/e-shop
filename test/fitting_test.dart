import 'package:flutter_test/flutter_test.dart';
import 'package:idol/features/product/fitting.dart';
import 'package:idol/features/product/product_page.dart';

void main() {
  test('a photo must be a supported type and at most 10MB', () {
    expect(fitPhotoOk('look.jpg', 100), isTrue);
    expect(fitPhotoOk('look.HEIC', 100), isTrue);
    expect(fitPhotoOk('look.gif', 100), isFalse);
    expect(fitPhotoOk('look.jpg', 0), isFalse);
    expect(fitPhotoOk('look.jpg', fitPhotoBytes + 1), isFalse);
  });

  test('profiles arrive as a list, a wrapper, or one object', () {
    expect(
      readProfiles([
        {'profileId': 'a', 'photo': '/a.jpg'},
      ]).single.photo,
      '/a.jpg',
    );
    expect(
      readProfiles({
        'profiles': [
          {'profileId': 'b', 'photo': ''},
        ],
      }).single.id,
      'b',
    );
    expect(readProfiles({'profileId': 'c'}).single.id, 'c');
    expect(readProfiles(null), isEmpty);
  });

  test('a job is terminal only when generation stopped', () {
    final job = readJob({'requestId': '1', 'status': 'processing'});
    expect(job!.done, isFalse);
    expect(readJob({'requestId': '1', 'status': 'complete'})!.done, isTrue);
    expect(readJob({'status': 'complete'}), isNull);
  });

  test('fitting is off unless the product says so', () {
    expect(readProduct({'name': 'топ', 'fitting': true}).fitting, isTrue);
    expect(readProduct({'name': 'топ'}).fitting, isFalse);
  });
}
