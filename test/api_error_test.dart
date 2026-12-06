import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_error.dart';
import 'package:idol/web_pages.dart';

void main() {
  test('reads message and field errors', () {
    final error = readApiError({
      'success': false,
      'message': 'Проверьте форму',
      'errors': [
        {'property': 'name', 'error': 'Слишком коротко'},
      ],
    }, statusCode: 400);

    expect(error.message, 'Проверьте форму');
    expect(error.statusCode, 400);
    expect(error.fields, {'name': 'Слишком коротко'});
  });

  test('uses the fallback when message is missing', () {
    expect(readApiError({'success': false}).message, AppText.requestFailed);
  });

  test('skips field errors that are not property and error strings', () {
    final error = readApiError({
      'message': 'Нет',
      'errors': [
        'bad',
        {'property': 1, 'error': 'x'},
      ],
    });

    expect(error.fields, isEmpty);
  });

  test('a 5xx message is shown only when it is Russian', () {
    expect(
      readApiError({
        'message': 'Call to a member function x() on null',
      }, statusCode: 500).message,
      AppText.requestFailed,
    );
    expect(
      readApiError({
        'message': 'Не удалось получить товары',
      }, statusCode: 500).message,
      'Не удалось получить товары',
    );
    expect(
      readApiError({'message': 'Bad input'}, statusCode: 400).message,
      'Bad input',
    );
  });

  test('reads a json string body', () {
    final error = readApiError('{"message":"Не найдено","success":false}');
    expect(error.message, 'Не найдено');
  });
}
