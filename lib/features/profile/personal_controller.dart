import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/giftcard/models/order_payment_info_card.dart';
import '../../core/api/generated/phone_auth/models/user_response.dart';
import '../../core/api/generated/phone_auth/models/user_response_fields_value.dart';
import '../../core/api/generated/user/models/phone_auth_code_dto.dart';
import '../../core/api/generated/user/models/phone_auth_dto.dart';
import '../../core/api/generated/user/models/success_response.dart';
import '../../core/api/generated/user/models/success_user_response.dart';
import '../../web_pages.dart';
import '../auth/auth_controller.dart';
import 'profile_controller.dart';

enum PersonalAction { confirmPhone, save }

class PersonalDraft {
  const PersonalDraft({
    this.name = '',
    this.lastName = '',
    this.email = '',
    this.birthday = '',
    this.gender = '',
    this.phoneDigits = '',
    this.mailing = false,
    this.shoeSize,
    this.clothingSize,
  });

  final String name;
  final String lastName;
  final String email;
  final String birthday;
  final String gender;
  final String phoneDigits;
  final bool mailing;
  final String? shoeSize;
  final String? clothingSize;

  String get fullName => joinFullName(name, lastName);

  PersonalDraft copyWith({
    String? name,
    String? lastName,
    String? email,
    String? birthday,
    String? gender,
    String? phoneDigits,
    bool? mailing,
    String? shoeSize,
    String? clothingSize,
  }) {
    return PersonalDraft(
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      birthday: birthday ?? this.birthday,
      gender: gender ?? this.gender,
      phoneDigits: phoneDigits ?? this.phoneDigits,
      mailing: mailing ?? this.mailing,
      shoeSize: shoeSize ?? this.shoeSize,
      clothingSize: clothingSize ?? this.clothingSize,
    );
  }
}

class PersonalState {
  const PersonalState({
    this.loading = false,
    this.saving = false,
    this.error,
    this.draft,
    this.saved,
    this.addresses = const [],
    this.cards = const [],
    this.shoeSizes = const {},
    this.clothingSizes = const {},
  });

  final bool loading;
  final bool saving;
  final String? error;
  final PersonalDraft? draft;
  final PersonalDraft? saved;
  final List<String> addresses;
  final List<BankCard> cards;
  final Map<String, String> shoeSizes;
  final Map<String, String> clothingSizes;

  PersonalState copyWith({
    bool? loading,
    bool? saving,
    String? error,
    bool clearError = false,
    PersonalDraft? draft,
    PersonalDraft? saved,
    List<String>? addresses,
    List<BankCard>? cards,
    Map<String, String>? shoeSizes,
    Map<String, String>? clothingSizes,
  }) {
    return PersonalState(
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      error: clearError ? null : error ?? this.error,
      draft: draft ?? this.draft,
      saved: saved ?? this.saved,
      addresses: addresses ?? this.addresses,
      cards: cards ?? this.cards,
      shoeSizes: shoeSizes ?? this.shoeSizes,
      clothingSizes: clothingSizes ?? this.clothingSizes,
    );
  }
}

class PhoneCodeSend {
  const PhoneCodeSend({this.error, this.timer});

  final String? error;
  final int? timer;
}

final personalProvider =
    NotifierProvider.autoDispose<PersonalController, PersonalState>(
      PersonalController.new,
    );

class PersonalController extends Notifier<PersonalState> {
  @override
  PersonalState build() {
    unawaited(Future.microtask(load));
    return const PersonalState(loading: true);
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, clearError: true);
    final api = ref.read(idolApiProvider);
    final cardsFuture = _cards();
    final addressesFuture = _addresses();
    final sizesFuture = _sizes();
    try {
      final user = await api.user.getCurrentUser();
      await ref.read(apiSessionProvider).writeUser(user);
      final cards = await cardsFuture;
      final addresses = await addressesFuture;
      final sizes = await sizesFuture;
      if (!ref.mounted) return;
      final draft = draftFromUser(user);
      state = PersonalState(
        draft: draft,
        saved: draft,
        cards: cards,
        addresses: addresses,
        shoeSizes: sizes.shoe,
        clothingSizes: sizes.clothing,
      );
    } on DioException catch (error) {
      if (!ref.mounted) return;
      final message = authFailure(error).message;
      if (state.draft != null) {
        state = state.copyWith(loading: false, error: message);
        return;
      }
      state = PersonalState(error: message);
    }
  }

  void setFullName(String raw) {
    final parts = splitFullName(raw);
    _edit(
      (draft) => draft.copyWith(name: parts.name, lastName: parts.lastName),
    );
  }

  void setBirthday(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    _edit((draft) => draft.copyWith(birthday: formatBirthday(digits)));
  }

  void setEmail(String value) {
    _edit((draft) => draft.copyWith(email: value));
  }

  void setPhoneDigits(String digits) {
    _edit((draft) => draft.copyWith(phoneDigits: digits));
  }

  void setGender(String gender) {
    _edit((draft) => draft.copyWith(gender: gender));
  }

  void setShoeSize(String code) {
    _edit((draft) => draft.copyWith(shoeSize: code));
  }

  void setClothingSize(String code) {
    _edit((draft) => draft.copyWith(clothingSize: code));
  }

  Future<PhoneCodeSend> sendPhoneCode() async {
    final draft = state.draft;
    if (draft == null || !phoneIsReady(draft.phoneDigits)) {
      return const PhoneCodeSend(error: AppText.authPhoneInvalid);
    }
    try {
      final sent = await ref
          .read(idolApiProvider)
          .user
          .postSymtrixUserChangePhone(
            body: PhoneAuthDTO(phone: compactPhone(draft.phoneDigits)),
          );
      return PhoneCodeSend(timer: phoneChangeTimer(sent));
    } on DioException catch (error) {
      final failure = authFailure(error);
      return PhoneCodeSend(error: failure.message, timer: failure.timer);
    }
  }

  /// Confirms the code, then writes the whole form. The phone in that
  /// body is the number that just passed the check.
  Future<String?> confirmPhone(String code) async {
    final draft = state.draft;
    if (draft == null || code.length != 4) return null;
    try {
      await ref
          .read(idolApiProvider)
          .user
          .postSymtrixUserConfirmChangePhone(
            body: PhoneAuthCodeDTO(
              phone: compactPhone(draft.phoneDigits),
              code: int.parse(code),
            ),
          );
    } on DioException catch (error) {
      return authFailure(error).message;
    }
    if (!ref.mounted) return null;
    final saved = state.saved;
    if (saved != null) {
      state = state.copyWith(
        saved: saved.copyWith(phoneDigits: draft.phoneDigits),
      );
    }
    await save();
    return null;
  }

  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || state.saving) return;
    if (!birthdayOk(draft.birthday)) {
      state = state.copyWith(error: AppText.birthdayInvalid);
      return;
    }
    state = state.copyWith(saving: true, clearError: true);
    try {
      final response = await ref
          .read(dioProvider)
          .post<Object?>('/api/user/update', data: personalUpdateBody(draft));
      if (!ref.mounted) return;
      final updated = _userFromUpdate(response.data);
      if (updated != null) {
        await ref.read(apiSessionProvider).writeUser(updated);
      }
      if (!ref.mounted) return;
      final next = updated == null ? draft : draftFromUser(updated);
      state = state.copyWith(
        saving: false,
        draft: next,
        saved: next,
        clearError: true,
      );
      ref.invalidate(cabinetProvider);
    } on DioException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(saving: false, error: authFailure(error).message);
    }
  }

  Future<void> deleteCard(String cardId) async {
    try {
      await ref
          .read(idolApiProvider)
          .api
          .deleteIdolDeleteUserCards(cardId: cardId);
      if (!ref.mounted) return;
      state = state.copyWith(
        cards: [
          for (final card in state.cards)
            if (card.cardId != cardId) card,
        ],
      );
    } on DioException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(error: authFailure(error).message);
    }
  }

  Future<bool> deleteAccount() async {
    try {
      await ref.read(idolApiProvider).user.deleteAppUserDelete();
      await endSession(ref.read(dioProvider), ref.read(apiSessionProvider));
      ref.invalidate(cabinetProvider);
      return true;
    } on DioException catch (error) {
      if (ref.mounted) {
        state = state.copyWith(error: authFailure(error).message);
      }
      return false;
    }
  }

  void _edit(PersonalDraft Function(PersonalDraft draft) change) {
    final draft = state.draft;
    if (draft == null) return;
    state = state.copyWith(draft: change(draft), clearError: true);
  }

  UserResponse? _userFromUpdate(Object? data) {
    if (data is! Map) return null;
    try {
      return SuccessUserResponse.fromJson(Map<String, Object?>.from(data)).user;
    } catch (_) {
      return null;
    }
  }

  Future<List<BankCard>> _cards() async {
    try {
      final response = await ref
          .read(idolApiProvider)
          .api
          .getIdolGetUserCards();
      return response.cards;
    } catch (_) {
      return const [];
    }
  }

  Future<List<String>> _addresses() async {
    try {
      final response = await ref
          .read(idolApiProvider)
          .userAccount
          .getAccountProfile();
      return [
        for (final profile in response.profiles ?? const [])
          if (profile.name.trim().isNotEmpty) profile.name.trim(),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<({Map<String, String> shoe, Map<String, String> clothing})>
  _sizes() async {
    try {
      final response = await ref.read(idolApiProvider).user.getAppUserSizes();
      return (shoe: response.shoeSizes, clothing: response.clothingSizes);
    } catch (_) {
      return (
        shoe: const <String, String>{},
        clothing: const <String, String>{},
      );
    }
  }
}

PersonalDraft draftFromUser(UserResponse user) {
  return PersonalDraft(
    name: user.name?.trim() ?? '',
    lastName: user.lastName?.trim() ?? '',
    email: user.email?.trim() ?? '',
    birthday: user.birthday?.trim() ?? '',
    gender: genderCode(user.gender),
    phoneDigits: personalPhoneDigits(user.phone ?? ''),
    mailing: user.mailing,
    shoeSize: fieldText(user, 'shoe_size'),
    clothingSize: fieldText(user, 'clothing_size'),
  );
}

String? fieldText(UserResponse user, String key) {
  final value = user.fields?[key];
  if (value is! UserResponseFieldsValueString) return null;
  final text = value.value.trim();
  return text.isEmpty ? null : text;
}

String genderCode(String? raw) {
  final value = raw?.trim().toUpperCase() ?? '';
  if (value == 'F' || value == 'M') return value;
  return '';
}

({String name, String lastName}) splitFullName(String raw) {
  final parts = raw
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return (name: '', lastName: '');
  if (parts.length == 1) return (name: parts.first, lastName: '');
  return (name: parts.first, lastName: parts.sublist(1).join(' '));
}

String joinFullName(String name, String lastName) {
  return [
    name,
    lastName,
  ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(' ');
}

/// National digits. A leading 7/8 is the country prefix when the text has
/// `+` or is longer than a national number.
String personalPhoneDigits(String raw) {
  var digits = raw.replaceAll(RegExp(r'\D'), '');
  final prefixed =
      raw.contains('+') ||
      (digits.length > 10 &&
          (digits.startsWith('7') || digits.startsWith('8')));
  if (prefixed && (digits.startsWith('7') || digits.startsWith('8'))) {
    digits = digits.substring(1);
  }
  if (digits.length > 10) digits = digits.substring(0, 10);
  return digits;
}

String compactPhone(String digits) => '+7$digits';

/// Shape the site posts: `+7 (932) 472-63-64`.
String formatUpdatePhone(String digits) {
  if (digits.length != 10) return digits.isEmpty ? '' : '+7$digits';
  return '+7 (${digits.substring(0, 3)}) ${digits.substring(3, 6)}-'
      '${digits.substring(6, 8)}-${digits.substring(8)}';
}

/// What the field shows after the icon, including `+7`.
String formatPersonalPhone(String digits) {
  if (digits.isEmpty) return '+7';
  final buffer = StringBuffer('+7 (');
  for (var i = 0; i < digits.length && i < 10; i++) {
    if (i == 3) buffer.write(') ');
    if (i == 6 || i == 8) buffer.write('-');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatBirthday(String digits) {
  final source = digits.length > 8 ? digits.substring(0, 8) : digits;
  final buffer = StringBuffer();
  for (var i = 0; i < source.length; i++) {
    if (i == 2 || i == 4) buffer.write('.');
    buffer.write(source[i]);
  }
  return buffer.toString();
}

bool birthdayOk(String value) {
  if (value.isEmpty) return true;
  final match = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})$').firstMatch(value);
  if (match == null) return false;
  final day = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final year = int.parse(match.group(3)!);
  if (month < 1 || month > 12 || year < 1900) return false;
  final date = DateTime(year, month, day);
  return date.year == year && date.month == month && date.day == day;
}

/// Generated update model drops nulls. The site sends unset sizes as null.
Map<String, Object?> personalUpdateBody(PersonalDraft draft) {
  return {
    'name': draft.name.trim(),
    'lastName': draft.lastName.trim(),
    'birthday': draft.birthday,
    'email': draft.email.trim(),
    'phone': formatUpdatePhone(draft.phoneDigits),
    'gender': draft.gender.isEmpty ? null : draft.gender,
    'mailing': draft.mailing,
    'shoeSize': draft.shoeSize,
    'clothingSize': draft.clothingSize,
    'updateClothingProcessedAt': false,
    'updateShoesProcessedAt': false,
  };
}

PersonalAction? personalAction(PersonalDraft draft, PersonalDraft saved) {
  if (draft.phoneDigits != saved.phoneDigits) {
    return phoneIsReady(draft.phoneDigits) ? PersonalAction.confirmPhone : null;
  }
  final dirty =
      draft.name != saved.name ||
      draft.lastName != saved.lastName ||
      draft.email != saved.email ||
      draft.birthday != saved.birthday ||
      draft.gender != saved.gender ||
      draft.shoeSize != saved.shoeSize ||
      draft.clothingSize != saved.clothingSize;
  return dirty ? PersonalAction.save : null;
}

String? sizeLabel(Map<String, String> options, String? code) {
  if (code == null || code.isEmpty) return null;
  return options[code] ?? code;
}

String cardTail(String cardName) {
  final digits = cardName.replaceAll(RegExp(r'\D'), '');
  if (digits.length >= 4) return '**${digits.substring(digits.length - 4)}';
  return cardName;
}

String? cardBrandAsset(String? systemName) {
  return switch (systemName?.toUpperCase()) {
    'MIR' => 'assets/icons/card_mir.svg',
    'VISA' => 'assets/icons/card_visa.svg',
    'MASTERCARD' || 'MASTER' || 'MC' => 'assets/icons/card_mastercard.svg',
    _ => null,
  };
}

// shortcut: request-change-phone has no timer, the sheet frame shows 30s
int phoneChangeTimer(SuccessResponse sent) {
  final timer = sent.additionalProperties['timer'];
  if (timer is int && timer > 0) return timer;
  if (timer is num && timer > 0) return timer.toInt();
  return 30;
}
