import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_loader.dart';
import '../../web_pages.dart';
import '../profile/profile_controller.dart';
import 'auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.fromCart = false});

  /// Checkout passes `road=cart` (the spec name) or `road=basket`.
  final bool fromCart;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (ref.read(authProvider).secondsLeft() > 0) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final notifier = ref.read(authProvider.notifier);
    return AuthView(
      auth: auth,
      secondsLeft: auth.secondsLeft(),
      onDigits: notifier.setDigits,
      onCode: (value) async {
        notifier.setCode(value);
        if (value.length != 4) return;
        final ok = await notifier.submitCode(fromCart: widget.fromCart);
        if (!ok || !context.mounted) return;
        ref.invalidate(cabinetProvider);
        context.pop(true);
      },
      onSend: notifier.sendCode,
      onResend: () => notifier.sendCode(),
      onEmail: () => notifier.sendCode(byEmail: true),
      onBack: notifier.backToPhone,
      onClose: () => context.pop(),
      onPrivacy: () =>
          context.push(profileWebLocation(AppText.privacy, '/privacy-policy/')),
    );
  }
}

class AuthView extends StatelessWidget {
  const AuthView({
    super.key,
    required this.auth,
    required this.secondsLeft,
    required this.onDigits,
    required this.onCode,
    required this.onSend,
    required this.onResend,
    required this.onEmail,
    required this.onBack,
    required this.onClose,
    required this.onPrivacy,
  });

  final AuthState auth;
  final int secondsLeft;
  final ValueChanged<String> onDigits;
  final ValueChanged<String> onCode;
  final VoidCallback onSend;
  final VoidCallback onResend;
  final VoidCallback onEmail;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final phoneStep = auth.step == AuthStep.phone;
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          SafeArea(bottom: false, child: _Bar(onClose: onClose)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s40,
                AppSpacing.s16,
                AppSpacing.s16,
              ),
              child: phoneStep ? _phone() : _code(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _phone() {
    final localInvalid =
        auth.digits.length == 10 && !auth.digits.startsWith('9');
    final message = localInvalid ? AppText.authPhoneInvalid : auth.error;
    final fieldError = localInvalid || message == AppText.authPhoneInvalid;
    final waiting = secondsLeft > 0;
    return Column(
      children: [
        Text(
          AppText.authPhoneLead,
          textAlign: TextAlign.center,
          style: AppTextStyles.textM,
        ),
        const SizedBox(height: AppSpacing.s24),
        _PhoneField(
          digits: auth.digits,
          invalid: fieldError,
          onChanged: onDigits,
        ),
        if (message != null) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.textM.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        _SendButton(
          enabled: auth.phoneReady && !waiting,
          loading: auth.loading,
          onPressed: onSend,
        ),
        if (waiting && auth.error != null) ...[
          const SizedBox(height: AppSpacing.s16),
          Text(
            resendWaitLabel(secondsLeft),
            textAlign: TextAlign.center,
            style: AppTextStyles.textM.copyWith(color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: AppSpacing.s24),
        const _OrLine(),
        const SizedBox(height: AppSpacing.s16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Social('assets/icons/auth_yandex.png', AppText.authYandex),
            SizedBox(width: AppSpacing.s8),
            _Social('assets/icons/auth_sber.png', AppText.authSber),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        _Consent(onPrivacy: onPrivacy),
      ],
    );
  }

  Widget _code() {
    final email = auth.email;
    final failed = auth.error != null;
    return Column(
      children: [
        Text(
          AppText.authCodeLead,
          textAlign: TextAlign.center,
          style: AppTextStyles.textM,
        ),
        const SizedBox(height: AppSpacing.s24),
        _CodeField(
          code: auth.code,
          invalid: failed && auth.code.isNotEmpty,
          onChanged: onCode,
        ),
        if (auth.error != null) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            auth.error!,
            textAlign: TextAlign.center,
            style: AppTextStyles.textM.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.s16),
        if (secondsLeft > 0)
          Text(
            resendWaitLabel(secondsLeft),
            textAlign: TextAlign.center,
            style: AppTextStyles.textM.copyWith(color: AppColors.textSecondary),
          )
        else
          Padding(
            padding: EdgeInsets.only(top: email == null ? 0 : AppSpacing.s16),
            child: Column(
              children: [
                _Link(
                  AppText.authResend,
                  onTap: auth.loading ? null : onResend,
                ),
                if (email != null) ...[
                  const SizedBox(height: AppSpacing.s16),
                  _Link(
                    '${AppText.authSendEmail}$email',
                    onTap: auth.loading ? null : onEmail,
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.s16),
        TextButton(
          onPressed: onBack,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s8,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            overlayColor: AppColors.backgroundBase.withValues(alpha: 0),
          ),
          child: Text(AppText.back.toUpperCase(), style: AppTextStyles.buttonS),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(AppText.authTitle.toUpperCase(), style: AppTextStyles.h2),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onClose,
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

class _PhoneField extends StatefulWidget {
  const _PhoneField({
    required this.digits,
    required this.invalid,
    required this.onChanged,
  });

  final String digits;
  final bool invalid;
  final ValueChanged<String> onChanged;

  @override
  State<_PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<_PhoneField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: formatNational(widget.digits));
    _focus = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(_PhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final formatted = formatNational(widget.digits);
    if (_controller.text != formatted) {
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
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
    final empty = widget.digits.isEmpty;
    final color = widget.invalid ? AppColors.error : AppColors.textPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: widget.invalid
            ? AppColors.backgroundError
            : empty
            ? AppColors.backgroundSecondary
            : AppColors.backgroundBase,
        border: Border(
          bottom: BorderSide(
            color: widget.invalid
                ? AppColors.error
                : empty
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s8,
          AppSpacing.s12,
          AppSpacing.s12,
          AppSpacing.s12,
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              'assets/icons/profile_phone.svg',
              width: 16,
              height: 16,
              colorFilter: widget.invalid
                  ? const ColorFilter.mode(AppColors.error, BlendMode.srcIn)
                  : null,
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(
              empty ? '+7' : '+7 ',
              style: AppTextStyles.textM.copyWith(
                color: widget.invalid
                    ? AppColors.error
                    : empty
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
              ),
            ),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                keyboardType: TextInputType.number,
                style: AppTextStyles.textM.copyWith(color: color),
                cursorColor: color,
                decoration: const InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  final digits = nationalDigits(value);
                  final formatted = formatNational(digits);
                  if (_controller.text != formatted) {
                    _controller.value = TextEditingValue(
                      text: formatted,
                      selection: TextSelection.collapsed(
                        offset: formatted.length,
                      ),
                    );
                  }
                  widget.onChanged(digits);
                },
              ),
            ),
            if (!empty)
              GestureDetector(
                onTap: () => widget.onChanged(''),
                behavior: HitTestBehavior.opaque,
                child: SvgPicture.asset(
                  'assets/icons/auth_clear.svg',
                  width: 16,
                  height: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CodeField extends StatefulWidget {
  const _CodeField({
    required this.code,
    required this.invalid,
    required this.onChanged,
  });

  final String code;
  final bool invalid;
  final ValueChanged<String> onChanged;

  @override
  State<_CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<_CodeField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.code);
    _focus = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(_CodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.code) {
      _controller.value = TextEditingValue(
        text: widget.code,
        selection: TextSelection.collapsed(offset: widget.code.length),
      );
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
    final color = widget.invalid ? AppColors.error : AppColors.textPrimary;
    return AutofillGroup(
      child: SizedBox(
        width: 200,
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s8),
                  Expanded(child: _box(i, color)),
                ],
              ],
            ),
            Positioned.fill(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                showCursor: false,
                enableInteractiveSelection: false,
                style: AppTextStyles.textM.copyWith(
                  color: AppColors.textPrimary.withValues(alpha: 0),
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.backgroundBase.withValues(alpha: 0),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isCollapsed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                onChanged: widget.onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(int index, Color color) {
    final digit = index < widget.code.length ? widget.code[index] : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: widget.invalid
            ? AppColors.backgroundError
            : AppColors.backgroundBase,
        border: Border(
          bottom: BorderSide(
            color: widget.invalid ? AppColors.error : AppColors.textSecondary,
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

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.enabled,
    required this.loading,
    required this.onPressed,
  });

  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final active = enabled || loading;
    final foreground = active
        ? AppColors.textInversion
        : AppColors.controlSecondaryDisabled;
    return AbsorbPointer(
      absorbing: loading,
      child: TextButton(
        onPressed: enabled ? onPressed : null,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(
            active ? AppColors.controlPrimary : AppColors.controlTertiary,
          ),
          foregroundColor: WidgetStatePropertyAll(foreground),
          overlayColor: WidgetStatePropertyAll(
            AppColors.backgroundBase.withValues(alpha: 0),
          ),
          splashFactory: NoSplash.splashFactory,
          elevation: const WidgetStatePropertyAll(0),
          minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 40)),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
        ),
        child: loading
            ? const AppLoader(size: 16, color: AppColors.textInversion)
            : Text(
                AppText.authSendCode.toUpperCase(),
                style: AppTextStyles.buttonL.copyWith(color: foreground),
              ),
      ),
    );
  }
}

class _OrLine extends StatelessWidget {
  const _OrLine();

  @override
  Widget build(BuildContext context) {
    Widget line() => const Expanded(
      child: Divider(height: 1, thickness: 1, color: AppColors.controlBorder),
    );
    return Row(
      children: [
        line(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          child: Text(
            AppText.authOr,
            style: AppTextStyles.textM.copyWith(color: AppColors.textSecondary),
          ),
        ),
        line(),
      ],
    );
  }
}

/// shortcut: taps do nothing, Yandex ID and Sber ID are not wired yet
class _Social extends StatelessWidget {
  const _Social(this.asset, this.label);

  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Image.asset(asset, width: 48, height: 48),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.text, {required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.textM.copyWith(
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}

class _Consent extends StatefulWidget {
  const _Consent({required this.onPrivacy});

  final VoidCallback onPrivacy;

  @override
  State<_Consent> createState() => _ConsentState();
}

class _ConsentState extends State<_Consent> {
  late final TapGestureRecognizer _tap;

  @override
  void initState() {
    super.initState();
    _tap = TapGestureRecognizer()..onTap = widget.onPrivacy;
  }

  @override
  void didUpdateWidget(_Consent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _tap.onTap = widget.onPrivacy;
  }

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.textM.copyWith(color: AppColors.textSecondary);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: AppText.authConsentLead),
          TextSpan(
            text: AppText.authConsentLink,
            style: style.copyWith(decoration: TextDecoration.underline),
            recognizer: _tap,
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
