import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/api/generated/phone_auth/models/user_response.dart';
import 'package:idol/core/api/generated/phone_auth/models/user_response_fields_value.dart';
import 'package:idol/core/api/generated/user/models/success_response.dart';
import 'package:idol/core/theme/app_theme.dart';
import 'package:idol/features/profile/personal_controller.dart';
import 'package:idol/features/profile/personal_screen.dart';
import 'package:idol/web_pages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('current user becomes the form', () {
    final draft = draftFromUser(
      const UserResponse(
        id: 1,
        name: 'Анна',
        lastName: 'Иванова',
        email: 'anna@example.com',
        gender: 'M',
        phone: '+79000000000',
        birthday: '10.01.1980',
        mailing: true,
        fields: {
          'clothing_size': UserResponseFieldsValueString('s'),
          'is_employee': UserResponseFieldsValueBoolean(false),
        },
      ),
    );

    expect(draft.fullName, 'Анна Иванова');
    expect(draft.phoneDigits, '9000000000');
    expect(draft.gender, 'M');
    expect(draft.clothingSize, 's');
    expect(draft.shoeSize, isNull);
  });

  test('update sends the whole form and a formatted phone', () {
    final body = personalUpdateBody(
      const PersonalDraft(
        name: 'Анна',
        lastName: 'Иванова',
        email: 'anna@example.com',
        birthday: '10.01.1980',
        gender: 'M',
        phoneDigits: '9324726364',
        mailing: true,
      ),
    );

    expect(body['phone'], '+7 (932) 472-63-64');
    expect(body['mailing'], isTrue);
    expect(body['shoeSize'], isNull);
    expect(body['clothingSize'], isNull);
    expect(body['updateShoesProcessedAt'], isFalse);
    expect(body['updateClothingProcessedAt'], isFalse);
    expect(body.containsKey('shoeSize'), isTrue);
  });

  test('phone change is the confirm action, other edits are save', () {
    const saved = PersonalDraft(
      name: 'Анна',
      lastName: 'Иванова',
      phoneDigits: '9000000000',
      gender: 'F',
    );
    expect(personalAction(saved, saved), isNull);
    expect(
      personalAction(saved.copyWith(email: 'a@b.c'), saved),
      PersonalAction.save,
    );
    expect(
      personalAction(saved.copyWith(phoneDigits: '9000000001'), saved),
      PersonalAction.confirmPhone,
    );
    expect(personalAction(saved.copyWith(phoneDigits: '900'), saved), isNull);
  });

  test('masks and card tail', () {
    expect(personalPhoneDigits('+79324726364'), '9324726364');
    expect(formatPersonalPhone('9324726364'), '+7 (932) 472-63-64');
    expect(formatBirthday('10011980'), '10.01.1980');
    expect(birthdayOk('10.01.1980'), isTrue);
    expect(birthdayOk('31.02.2020'), isFalse);
    expect(birthdayOk(''), isTrue);
    expect(cardTail('220220******2424'), '**2424');
    expect(cardBrandAsset('MIR'), 'assets/icons/card_mir.svg');
    expect(phoneChangeTimer(const SuccessResponse()), 30);
    expect(
      phoneChangeTimer(
        const SuccessResponse(additionalProperties: {'timer': 15}),
      ),
      15,
    );
    expect(splitFullName('Анна Иванова Петрова').lastName, 'Иванова Петрова');
  });

  testWidgets('filled form shows the address, card and save', (tester) async {
    const saved = PersonalDraft(
      name: 'Анна',
      lastName: 'Иванова',
      email: 'anna@example.com',
      birthday: '10.01.1980',
      gender: 'M',
      phoneDigits: '9000000000',
      mailing: true,
    );
    var savedTap = false;
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(
        PersonalView(
          draft: saved.copyWith(email: 'next@example.com'),
          saved: saved,
          cityName: 'Москва и область',
          onCity: () {},
          saving: false,
          error: null,
          addresses: const ['г Казань, ул Баумана, д 1'],
          cards: const [
            PersonalCard(
              id: 'card-1',
              tail: '**2424',
              brand: 'assets/icons/card_mir.svg',
            ),
          ],
          clothingLabel: 'S (44)',
          shoeLabel: null,
          onName: (_) {},
          onBirthday: (_) {},
          onEmail: (_) {},
          onPhoneDigits: (_) {},
          onGender: (_) {},
          onClothing: () {},
          onShoe: () {},
          onDeleteCard: (_) {},
          onDelete: () {},
          onSave: () => savedTap = true,
          onConfirmPhone: () {},
        ),
      ),
    );

    expect(find.text('МОИ ДАННЫЕ'), findsOneWidget);
    expect(find.text('Москва и область'), findsOneWidget);
    expect(find.text('Анна Иванова'), findsOneWidget);
    expect(find.text('СОХРАНЕННЫЕ АДРЕСА'), findsOneWidget);
    expect(find.text('г Казань, ул Баумана, д 1'), findsOneWidget);
    expect(find.text('НОВЫЙ АДРЕС'), findsOneWidget);
    expect(find.text('**2424'), findsOneWidget);
    expect(find.text(AppText.man), findsOneWidget);
    expect(find.text('S (44)'), findsOneWidget);
    expect(find.text('СОХРАНИТЬ'), findsOneWidget);
    await tester.tap(find.text('СОХРАНИТЬ'));
    expect(savedTap, isTrue);
  });

  testWidgets('save is disabled until the form changes', (tester) async {
    const saved = PersonalDraft(name: 'Анна');
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(
        PersonalView(
          draft: saved,
          saved: saved,
          cityName: 'Москва',
          onCity: () {},
          saving: false,
          error: null,
          addresses: const [],
          cards: const [],
          clothingLabel: null,
          shoeLabel: null,
          onName: (_) {},
          onBirthday: (_) {},
          onEmail: (_) {},
          onPhoneDigits: (_) {},
          onGender: (_) {},
          onClothing: () {},
          onShoe: () {},
          onDeleteCard: (_) {},
          onDelete: () {},
          onSave: () {},
          onConfirmPhone: () {},
        ),
      ),
    );

    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'СОХРАНИТЬ'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a new phone asks for a code', (tester) async {
    const saved = PersonalDraft(phoneDigits: '9000000000', gender: 'F');
    var confirmed = false;
    var openedCity = false;
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(
        PersonalView(
          draft: saved.copyWith(phoneDigits: '9000000001'),
          saved: saved,
          cityName: 'Казань',
          onCity: () => openedCity = true,
          saving: false,
          error: null,
          addresses: const [],
          cards: const [],
          clothingLabel: null,
          shoeLabel: null,
          onName: (_) {},
          onBirthday: (_) {},
          onEmail: (_) {},
          onPhoneDigits: (_) {},
          onGender: (_) {},
          onClothing: () {},
          onShoe: () {},
          onDeleteCard: (_) {},
          onDelete: () {},
          onSave: () {},
          onConfirmPhone: () => confirmed = true,
        ),
      ),
    );

    expect(find.text('Казань'), findsOneWidget);
    await tester.tap(find.text('Казань'));
    expect(openedCity, isTrue);
    expect(find.text('ПОДТВЕРДИТЬ'), findsOneWidget);
    expect(find.text('ПОДТВЕРДИТЬ НОМЕР'), findsOneWidget);
    await tester.tap(find.text('ПОДТВЕРДИТЬ НОМЕР'));
    expect(confirmed, isTrue);
  });
}

Widget _app(Widget home) {
  return MaterialApp(theme: AppTheme.light, home: home);
}
