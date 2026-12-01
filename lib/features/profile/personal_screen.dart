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
import '../../core/widgets/app_refresh.dart';
import '../../web_pages.dart';
import '../auth/auth_controller.dart';
import '../product/product_info.dart';
import 'personal_controller.dart';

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
              const _Bar(),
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

class PersonalView extends StatefulWidget {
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
  State<PersonalView> createState() => _PersonalViewState();
}

class _PersonalViewState extends State<PersonalView> {
  @override
  Widget build(BuildContext context) {
    final action = personalAction(widget.draft, widget.saved);
    final phoneDirty = widget.draft.phoneDigits != widget.saved.phoneDigits;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _Bar(),
            Expanded(
              child: AppRefresh(
                onRefresh: widget.onRefresh ?? () async {},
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
                          _CityLine(
                            name: widget.cityName,
                            onTap: widget.onCity,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _NameField(
                            text: widget.draft.fullName,
                            onChanged: widget.onName,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _BirthdayField(
                            text: widget.draft.birthday,
                            onChanged: widget.onBirthday,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Row(
                            children: [
                              Expanded(
                                child: _PhoneField(
                                  digits: widget.draft.phoneDigits,
                                  emphasize: phoneDirty,
                                  onChanged: widget.onPhoneDigits,
                                ),
                              ),
                              if (action == PersonalAction.confirmPhone) ...[
                                const SizedBox(width: AppSpacing.s8),
                                _ConfirmChip(onTap: widget.onConfirmPhone),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _EmailField(
                            text: widget.draft.email,
                            onChanged: widget.onEmail,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Row(
                            children: [
                              Expanded(
                                child: _SizeField(
                                  hint: AppText.clothingSize,
                                  value: widget.clothingLabel,
                                  onTap: widget.onClothing,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s16),
                              Expanded(
                                child: _SizeField(
                                  hint: AppText.shoeSize,
                                  value: widget.shoeLabel,
                                  onTap: widget.onShoe,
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
                                  selected: widget.draft.gender == 'F',
                                  onTap: () => widget.onGender('F'),
                                ),
                                const SizedBox(width: AppSpacing.s24),
                                _Gender(
                                  label: AppText.man,
                                  selected: widget.draft.gender == 'M',
                                  onTap: () => widget.onGender('M'),
                                ),
                              ],
                            ),
                          ),
                          if (widget.error != null) ...[
                            const SizedBox(height: AppSpacing.s16),
                            Text(
                              widget.error!,
                              style: AppTextStyles.textM.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s24),
                            child: GestureDetector(
                              onTap: widget.onDelete,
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
                              loading: widget.saving,
                              onPressed: widget.saving || action == null
                                  ? null
                                  : action == PersonalAction.confirmPhone
                                  ? widget.onConfirmPhone
                                  : widget.onSave,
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
                    _Addresses(addresses: widget.addresses),
                    if (widget.cards.isNotEmpty) ...[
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
                            for (var i = 0; i < widget.cards.length; i++) ...[
                              if (i > 0) const SizedBox(height: AppSpacing.s16),
                              _CardRow(
                                card: widget.cards[i],
                                onDelete: () =>
                                    widget.onDeleteCard(widget.cards[i].id),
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

class _Bar extends StatelessWidget {
  const _Bar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(AppText.myData.toUpperCase(), style: AppTextStyles.h2),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => context.pop(),
              padding: const EdgeInsets.all(AppSpacing.s8),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              icon: SvgPicture.asset(
                'assets/icons/auth_back.svg',
                width: 24,
                height: 24,
              ),
            ),
          ),
        ],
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

class _NameField extends StatelessWidget {
  const _NameField({required this.text, required this.onChanged});

  final String text;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Editor(
      text: text,
      hint: AppText.fullName,
      icon: 'assets/icons/profile_user.svg',
      clear: true,
      capitalization: TextCapitalization.words,
      onChanged: onChanged,
    );
  }
}

class _BirthdayField extends StatelessWidget {
  const _BirthdayField({required this.text, required this.onChanged});

  final String text;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Editor(
      text: text,
      hint: AppText.birthday,
      icon: 'assets/icons/personal_calendar.svg',
      clear: true,
      keyboard: TextInputType.number,
      format: (value) => formatBirthday(value.replaceAll(RegExp(r'\D'), '')),
      onChanged: onChanged,
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField({required this.text, required this.onChanged});

  final String text;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final verified = text.contains('@') && text.contains('.');
    return _Editor(
      text: text,
      hint: AppText.email,
      icon: 'assets/icons/profile_mail.svg',
      keyboard: TextInputType.emailAddress,
      trailing: verified
          ? SvgPicture.asset('assets/icons/check.svg', width: 12, height: 12)
          : null,
      onChanged: onChanged,
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({
    required this.digits,
    required this.emphasize,
    required this.onChanged,
  });

  final String digits;
  final bool emphasize;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Editor(
      text: formatPersonalPhone(digits),
      icon: 'assets/icons/profile_phone.svg',
      keyboard: TextInputType.phone,
      emphasize: emphasize,
      dimPlaceholder: digits.isEmpty,
      format: (value) => formatPersonalPhone(personalPhoneDigits(value)),
      onChanged: (value) => onChanged(personalPhoneDigits(value)),
    );
  }
}

class _Editor extends StatefulWidget {
  const _Editor({
    required this.text,
    required this.icon,
    required this.onChanged,
    this.hint,
    this.clear = false,
    this.trailing,
    this.keyboard,
    this.capitalization = TextCapitalization.none,
    this.emphasize = false,
    this.dimPlaceholder = false,
    this.format,
  });

  final String text;
  final String icon;
  final ValueChanged<String> onChanged;
  final String? hint;
  final bool clear;
  final Widget? trailing;
  final TextInputType? keyboard;
  final TextCapitalization capitalization;
  final bool emphasize;
  final bool dimPlaceholder;
  final String Function(String value)? format;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final TextEditingController _controller;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
    _focus = FocusNode()..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(_Editor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && _controller.text != widget.text) {
      _controller.text = widget.text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final empty = widget.text.isEmpty || widget.dimPlaceholder;
    final color = empty && !_focus.hasFocus
        ? AppColors.textPrimaryDisabled
        : AppColors.textPrimary;
    return _Underline(
      emphasize: widget.emphasize || _focus.hasFocus,
      child: Row(
        children: [
          SvgPicture.asset(widget.icon, width: 16, height: 16),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              keyboardType: widget.keyboard,
              textCapitalization: widget.capitalization,
              style: AppTextStyles.textM.copyWith(color: color),
              cursorColor: AppColors.textPrimary,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: widget.hint,
                hintStyle: AppTextStyles.textM.copyWith(
                  color: AppColors.textPrimaryDisabled,
                ),
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (value) {
                final next = widget.format?.call(value) ?? value;
                if (next != value) {
                  _controller.value = TextEditingValue(
                    text: next,
                    selection: TextSelection.collapsed(offset: next.length),
                  );
                }
                widget.onChanged(next);
              },
            ),
          ),
          if (widget.clear && _controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _controller.clear();
                widget.onChanged('');
              },
              behavior: HitTestBehavior.opaque,
              child: SvgPicture.asset(
                'assets/icons/auth_clear.svg',
                width: 16,
                height: 16,
              ),
            )
          else if (widget.trailing != null)
            widget.trailing!,
        ],
      ),
    );
  }
}

class _SizeField extends StatelessWidget {
  const _SizeField({
    required this.hint,
    required this.value,
    required this.onTap,
  });

  final String hint;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = value;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _Underline(
            padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selected ?? hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.textM.copyWith(
                      color: selected == null
                          ? AppColors.textPrimaryDisabled
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: math.pi / 2,
                  child: SvgPicture.asset(
                    'assets/icons/profile_chevron.svg',
                    width: 16,
                    height: 16,
                  ),
                ),
              ],
            ),
          ),
          if (selected != null)
            Positioned(
              left: 12,
              top: -5,
              child: ColoredBox(
                color: AppColors.backgroundBase,
                child: Text(hint.toUpperCase(), style: AppTextStyles.caption),
              ),
            ),
        ],
      ),
    );
  }
}

class _Gender extends StatelessWidget {
  const _Gender({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: Center(
                child: Container(
                  width: 12,
                  height: 12,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.backgroundBase,
                    border: Border.all(color: AppColors.controlPrimary),
                  ),
                  child: selected
                      ? Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.controlPrimary,
                          ),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s4),
            Text(label, style: AppTextStyles.textM),
          ],
        ),
      ),
    );
  }
}

class _ConfirmChip extends StatelessWidget {
  const _ConfirmChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.controlPrimary, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          child: Text(
            AppText.confirm.toUpperCase(),
            style: AppTextStyles.buttonS,
          ),
        ),
      ),
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.card, required this.onDelete});

  final PersonalCard card;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final brand = card.brand;
    return Row(
      children: [
        if (brand != null) ...[
          SvgPicture.asset(brand, width: 32, height: 24),
          const SizedBox(width: AppSpacing.s8),
        ],
        Expanded(child: Text(card.tail, style: AppTextStyles.textM)),
        GestureDetector(
          onTap: onDelete,
          behavior: HitTestBehavior.opaque,
          child: SvgPicture.asset(
            'assets/icons/auth_clear.svg',
            width: 16,
            height: 16,
          ),
        ),
      ],
    );
  }
}

class _Underline extends StatelessWidget {
  const _Underline({
    required this.child,
    this.emphasize = false,
    this.padding = const EdgeInsets.fromLTRB(8, 11, 12, 11),
  });

  final Widget child;
  final bool emphasize;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: emphasize ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
      child: Padding(padding: padding, child: child),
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

class _PhoneCodeSheet extends ConsumerStatefulWidget {
  const _PhoneCodeSheet();

  @override
  ConsumerState<_PhoneCodeSheet> createState() => _PhoneCodeSheetState();
}

class _PhoneCodeSheetState extends ConsumerState<_PhoneCodeSheet> {
  final TextEditingController _code = TextEditingController();
  final FocusNode _focus = FocusNode();
  Timer? _clock;
  int _seconds = 0;
  String? _error;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
      _send();
    });
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _seconds <= 0) return;
      setState(() => _seconds -= 1);
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final sent = await ref.read(personalProvider.notifier).sendPhoneCode();
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = sent.error;
      if (sent.timer != null && sent.timer! > 0) _seconds = sent.timer!;
    });
  }

  Future<void> _submit(String value) async {
    if (value.length != 4 || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await ref.read(personalProvider.notifier).confirmPhone(value);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _sending = false;
        _error = error;
      });
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.backgroundBase,
        boxShadow: AppShadows.top,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s8,
              AppSpacing.s16,
              AppSpacing.s24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 27, height: 2, color: AppColors.textSecondary),
                const SizedBox(height: AppSpacing.s16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 32),
                    child: Text(
                      AppText.phoneConfirmTitle.toUpperCase(),
                      style: AppTextStyles.h2,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  AppText.authCodeLead,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.textM,
                ),
                const SizedBox(height: AppSpacing.s16),
                SizedBox(
                  width: 200,
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < 4; i++) ...[
                            if (i > 0) const SizedBox(width: AppSpacing.s8),
                            Expanded(child: _codeCell(i)),
                          ],
                        ],
                      ),
                      Positioned.fill(
                        child: TextField(
                          controller: _code,
                          focusNode: _focus,
                          keyboardType: TextInputType.number,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          showCursor: false,
                          enableInteractiveSelection: false,
                          style: AppTextStyles.textM.copyWith(
                            color: AppColors.backgroundBase.withValues(
                              alpha: 0,
                            ),
                          ),
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: Color(0x00000000),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isCollapsed: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          onChanged: (value) {
                            setState(() => _error = null);
                            _submit(value);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                if (_error != null)
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.textM.copyWith(color: AppColors.error),
                  )
                else if (_seconds > 0)
                  Text(
                    resendWaitLabel(_seconds),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.textM.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  GestureDetector(
                    onTap: _sending ? null : _send,
                    child: Text(
                      AppText.authResend,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.textM,
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            top: AppSpacing.s8,
            right: AppSpacing.s8,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 24, height: 24),
              icon: SvgPicture.asset(
                'assets/icons/personal_close.svg',
                width: 24,
                height: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _codeCell(int index) {
    final digit = index < _code.text.length ? _code.text[index] : null;
    final color = _error != null ? AppColors.error : AppColors.textPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: _error != null ? AppColors.error : AppColors.textSecondary,
          ),
        ),
      ),
      child: SizedBox(
        height: 40,
        child: Center(
          child: Text(
            digit ?? '•',
            style: AppTextStyles.textM.copyWith(
              color: digit == null ? AppColors.textPrimaryDisabled : color,
            ),
          ),
        ),
      ),
    );
  }
}
