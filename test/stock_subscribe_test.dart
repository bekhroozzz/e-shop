import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/api_client.dart';
import 'package:idol/features/cart/size_sheet.dart';
import 'package:idol/features/product/stock_subscribe.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('form keeps a mobile number and requires email', () {
    final ok = checkStockForm(
      name: 'Анна',
      phone: '+7 (900) 000-00-00',
      email: 'a@b.ru',
    );
    expect(ok.name, 'Анна');
    expect(ok.phone, '+79000000000');
    expect(ok.email, 'a@b.ru');
    expect(ok.nameError, isNull);
    expect(ok.phoneError, isNull);
    expect(ok.emailError, isNull);

    final empty = checkStockForm(name: '', phone: '', email: 'a@b.ru');
    expect(empty.name, isNull);
    expect(empty.phone, isNull);

    final bad = checkStockForm(name: 'А', phone: '123', email: 'nope');
    expect(bad.nameError, AppText.nameShort);
    expect(bad.phoneError, AppText.phoneInvalid);
    expect(bad.emailError, AppText.emailInvalid);
  });

  test('notice names the size and the city', () {
    expect(
      AppText.stockNotice('L', 'Москва и область'),
      'Мы уведомим вас, когда размер L появится в Москва и область',
    );
    expect(
      AppText.stockNotice('', 'Москва'),
      'Мы уведомим вас, когда товар появится в Москва',
    );
  });

  testWidgets('an unavailable size opens the notify form', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionUserProvider.overrideWith((ref) async => null)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSizeSheet(context, const [
                SizeOption(id: 1, name: 'S', available: true, note: ''),
                SizeOption(id: 2, name: 'L', available: false, note: ''),
              ]),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('L'));
    await tester.pumpAndSettle();
    expect(find.text(AppText.subscribe.toUpperCase()), findsOneWidget);
    expect(find.textContaining('размер L'), findsOneWidget);
  });
}
