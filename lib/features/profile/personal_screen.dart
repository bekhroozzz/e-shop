import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_nav_bar.dart';
import '../../core/widgets/app_refresh.dart';
import '../../web_pages.dart';
import '../auth/auth_controller.dart';
import '../city/city_picker.dart';
import 'personal_controller.dart';

part 'personal_fields.dart';

class PersonalScreen extends ConsumerWidget {
  const PersonalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(personalProvider);
    final draft = state.draft;
    final saved = state.saved;
    if (draft == null || saved == null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundBase,
        body: SafeArea(
          child: Column(
            children: [
              AppNavBar(title: AppText.myData, onBack: () => context.pop()),
              Expanded(
                child: state.loading
                    ? const Center(child: AppLoader())
                    : AppErrorState(
                        message: state.error ?? AppText.requestFailed,
                        onRetry: () =>
                            ref.read(personalProvider.notifier).load(),
                      ),
              ),
            ],
          ),
        ),
      );
    }
    final notifier = ref.read(personalProvider.notifier);
    return PersonalView(
      draft: draft,
      saved: saved,
      cityName: ref.watch(cityProvider).name,
      onCity: () => showCities(context),
      saving: state.saving,
      error: state.error,
      addresses: state.addresses,
      cards: [
        for (final card in state.cards)
          PersonalCard(
            id: card.cardId,
            tail: cardTail(card.cardName),
            brand: cardBrandAsset(card.systemName),
          ),
      ],
      clothingLabel: sizeLabel(state.clothingSizes, draft.clothingSize),
      shoeLabel: sizeLabel(state.shoeSizes, draft.shoeSize),
      onName: notifier.setFullName,
      onBirthday: notifier.setBirthday,
      onEmail: notifier.setEmail,
      onPhoneDigits: notifier.setPhoneDigits,
      onGender: notifier.setGender,
      onClothing: () =>
          _pickSize(context, state.clothingSizes, notifier.setClothingSize),
      onShoe: () => _pickSize(context, state.shoeSizes, notifier.setShoeSize),
      onDeleteCard: notifier.deleteCard,
      onDelete: () => _delete(context, ref),
      onSave: notifier.save,
      onConfirmPhone: () => _confirmPhone(context, ref),
      onRefresh: () => refreshPage(ref, () => notifier.load()),
    );
  }

  Future<void> _pickSize(
    BuildContext context,
    Map<String, String> options,
    ValueChanged<String> onPicked,
  ) async {
    final code = await showPersonalSizes(context, options);
    if (code != null) onPicked(code);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundBase,
        shape: const RoundedRectangleBorder(),
        title: Text(AppText.deleteAccount, style: AppTextStyles.h3),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppText.cancel, style: AppTextStyles.buttonS),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppText.delete, style: AppTextStyles.buttonS),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final ok = await ref.read(personalProvider.notifier).deleteAccount();
    if (ok && context.mounted) context.pop();
  }

  Future<void> _confirmPhone(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      barrierColor: const Color(0x4D000000),
      backgroundColor: AppColors.backgroundBase,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: const _PhoneCodeSheet(),
      ),
    );
  }
}

class PersonalCard {
  const PersonalCard({required this.id, required this.tail, this.brand});

  final String id;
  final String tail;
  final String? brand;
}

class PersonalView extends StatelessWidget {
  const PersonalView({
    super.key,
    required this.draft,
    required this.saved,
    required this.cityName,
    required this.onCity,
    required this.saving,
    required this.error,
    required this.addresses,
    required this.cards,
    required this.clothingLabel,
    required this.shoeLabel,
    required this.onName,
    required this.onBirthday,
    required this.onEmail,
    required this.onPhoneDigits,
    required this.onGender,
    required this.onClothing,
    required this.onShoe,
    required this.onDeleteCard,
    required this.onDelete,
    required this.onSave,
    required this.onConfirmPhone,
    this.onRefresh,
  });

  final PersonalDraft draft;
  final PersonalDraft saved;
  final String cityName;
  final VoidCallback onCity;
  final bool saving;
  final String? error;
  final List<String> addresses;
  final List<PersonalCard> cards;
  final String? clothingLabel;
  final String? shoeLabel;
  final ValueChanged<String> onName;
  final ValueChanged<String> onBirthday;
  final ValueChanged<String> onEmail;
  final ValueChanged<String> onPhoneDigits;
  final ValueChanged<String> onGender;
  final VoidCallback onClothing;
  final VoidCallback onShoe;
  final ValueChanged<String> onDeleteCard;
  final VoidCallback onDelete;
  final VoidCallback onSave;
  final VoidCallback onConfirmPhone;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final action = personalAction(draft, saved);
    final phoneDirty = draft.phoneDigits != saved.phoneDigits;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppNavBar(title: AppText.myData, onBack: () => context.pop()),
            Expanded(
              child: AppRefresh(
                onRefresh: onRefresh ?? () async {},
                child: ListView(
                  physics: appRefreshPhysics,
                  padding: EdgeInsets.only(bottom: bottom + AppSpacing.s24),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        AppSpacing.s24,
                        AppSpacing.s16,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CityLine(name: cityName, onTap: onCity),
                          const SizedBox(height: AppSpacing.s16),
                          _NameField(text: draft.fullName, onChanged: onName),
                          const SizedBox(height: AppSpacing.s16),
                          _BirthdayField(
                            text: draft.birthday,
                            onChanged: onBirthday,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Row(
                            children: [
                              Expanded(
                                child: _PhoneField(
                                  digits: draft.phoneDigits,
                                  emphasize: phoneDirty,
                                  onChanged: onPhoneDigits,
                                ),
                              ),
                              if (action == PersonalAction.confirmPhone) ...[
                                const SizedBox(width: AppSpacing.s8),
                                _ConfirmChip(onTap: onConfirmPhone),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _EmailField(text: draft.email, onChanged: onEmail),
                          const SizedBox(height: AppSpacing.s16),
                          Row(
                            children: [
                              Expanded(
                                child: _SizeField(
                                  hint: AppText.clothingSize,
                                  value: clothingLabel,
                                  onTap: onClothing,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s16),
                              Expanded(
                                child: _SizeField(
                                  hint: AppText.shoeSize,
                                  value: shoeLabel,
                                  onTap: onShoe,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s8),
                            child: Row(
                              children: [
                                _Gender(
                                  label: AppText.woman,
                                  selected: draft.gender == 'F',
                                  onTap: () => onGender('F'),
                                ),
                                const SizedBox(width: AppSpacing.s24),
                                _Gender(
                                  label: AppText.man,
                                  selected: draft.gender == 'M',
                                  onTap: () => onGender('M'),
                                ),
                              ],
                            ),
                          ),
                          if (error != null) ...[
                            const SizedBox(height: AppSpacing.s16),
                            Text(
                              error!,
                              style: AppTextStyles.textM.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s24),
                            child: GestureDetector(
                              onTap: onDelete,
                              behavior: HitTestBehavior.opaque,
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/icons/trash.svg',
                                    width: 16,
                                    height: 16,
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  Text(
                                    AppText.deleteAccount,
                                    style: AppTextStyles.textM,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s24),
                            child: AppButton(
                              label: action == PersonalAction.confirmPhone
                                  ? AppText.confirmPhone
                                  : AppText.save,
                              expand: true,
                              loading: saving,
                              onPressed: saving || action == null
                                  ? null
                                  : action == PersonalAction.confirmPhone
                                  ? onConfirmPhone
                                  : onSave,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 49,
                      child: Divider(
                        height: 49,
                        thickness: 1,
                        color: AppColors.controlBorder,
                      ),
                    ),
                    _Addresses(addresses: addresses),
                    if (cards.isNotEmpty) ...[
                      const SizedBox(
                        height: 49,
                        child: Divider(
                          height: 49,
                          thickness: 1,
                          color: AppColors.controlBorder,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s16,
                          AppSpacing.s16,
                          AppSpacing.s16,
                          AppSpacing.s24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppText.savedCards.toUpperCase(),
                              style: AppTextStyles.h2,
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            for (var i = 0; i < cards.length; i++) ...[
                              if (i > 0) const SizedBox(height: AppSpacing.s16),
                              _CardRow(
                                card: cards[i],
                                onDelete: () => onDeleteCard(cards[i].id),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityLine extends StatelessWidget {
  const _CityLine({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final empty = name.trim().isEmpty;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _Underline(
        child: Row(
          children: [
            SvgPicture.asset(
              'assets/icons/profile_pin.svg',
              width: 16,
              height: 16,
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                empty ? AppText.locality : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.textM.copyWith(
                  color: empty
                      ? AppColors.textPrimaryDisabled
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Addresses extends StatelessWidget {
  const _Addresses({required this.addresses});

  final List<String> addresses;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        0,
        AppSpacing.s16,
        AppSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppText.savedAddresses.toUpperCase(), style: AppTextStyles.h2),
          const SizedBox(height: AppSpacing.s16),
          for (var i = 0; i < addresses.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s16),
            Row(
              children: [
                Expanded(child: Text(addresses[i], style: AppTextStyles.textM)),
                const SizedBox(width: AppSpacing.s8),
                SvgPicture.asset(
                  'assets/icons/personal_edit.svg',
                  width: 16,
                  height: 16,
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          const _GrayButton(AppText.newAddress),
        ],
      ),
    );
  }
}

class _GrayButton extends StatelessWidget {
  const _GrayButton(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.loyaltyCard,
      child: SizedBox(
        width: double.infinity,
        height: 40,
        child: Center(
          child: Text(
            label.toUpperCase(),
            style: AppTextStyles.buttonL.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

Future<String?> showPersonalSizes(
  BuildContext context,
  Map<String, String> options,
) {
  if (options.isEmpty) return Future.value();
  final entries = options.entries.toList();
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.backgroundBase,
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final entry in entries)
            GestureDetector(
              onTap: () => Navigator.pop(context, entry.key),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s12,
                ),
                child: Text(entry.value, style: AppTextStyles.textM),
              ),
            ),
        ],
      ),
    ),
  );
}
