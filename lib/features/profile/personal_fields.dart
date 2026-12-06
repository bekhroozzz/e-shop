part of 'personal_screen.dart';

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
