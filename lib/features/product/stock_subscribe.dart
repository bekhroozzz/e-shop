import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/api/generated/catalog/models/product_subscribe_data_request.dart';
import '../../core/api/generated/phone_auth/models/user_response.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/sheet_page.dart';
import '../../web_pages.dart';
import '../city/city_picker.dart';
import '../profile/personal_controller.dart';

/// `POST /api/catalog/subscribe/{productId}/`. [productId] is the size offer.
Future<void> showStockSubscribe(
  BuildContext context, {
  required int productId,
  required String sizeName,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          StockSubscribePage(productId: productId, sizeName: sizeName),
    ),
  );
}

/// Empty name and phone stay out of the body. Email is required.
({
  String? name,
  String? phone,
  String? email,
  String? nameError,
  String? phoneError,
  String? emailError,
})
checkStockForm({
  required String name,
  required String phone,
  required String email,
}) {
  final trimmedName = name.trim();
  final trimmedEmail = email.trim();
  final digits = personalPhoneDigits(phone);
  return (
    name: trimmedName.isEmpty ? null : trimmedName,
    phone: digits.isEmpty ? null : compactPhone(digits),
    email: trimmedEmail,
    nameError: trimmedName.isNotEmpty && trimmedName.length < 2
        ? AppText.nameShort
        : null,
    phoneError:
        digits.isNotEmpty && (digits.length != 10 || !digits.startsWith('9'))
        ? AppText.phoneInvalid
        : null,
    emailError: !trimmedEmail.contains('@') || !trimmedEmail.contains('.')
        ? AppText.emailInvalid
        : null,
  );
}

class StockSubscribePage extends ConsumerStatefulWidget {
  const StockSubscribePage({
    super.key,
    required this.productId,
    required this.sizeName,
  });

  final int productId;
  final String sizeName;

  @override
  ConsumerState<StockSubscribePage> createState() => _StockSubscribePageState();
}

class _StockSubscribePageState extends ConsumerState<StockSubscribePage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _formError;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_prefill);
  }

  Future<void> _prefill() async {
    try {
      final user = await ref.read(sessionUserProvider.future);
      if (!mounted || user == null) return;
      setState(() => _apply(user));
    } on Object {
      return;
    }
  }

  void _apply(UserResponse user) {
    final name = joinFullName(user.name ?? '', user.lastName ?? '');
    if (name.isNotEmpty) _name.text = name;
    final email = user.email?.trim() ?? '';
    if (email.isNotEmpty) _email.text = email;
    final digits = personalPhoneDigits(user.phone ?? '');
    if (digits.isNotEmpty) _phone.text = formatPersonalPhone(digits);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _onPhone(String value) {
    final digits = personalPhoneDigits(value);
    final text = digits.isEmpty ? '' : formatPersonalPhone(digits);
    _phone.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Future<void> _submit() async {
    final form = checkStockForm(
      name: _name.text,
      phone: _phone.text,
      email: _email.text,
    );
    setState(() {
      _nameError = form.nameError;
      _phoneError = form.phoneError;
      _emailError = form.emailError;
      _formError = null;
    });
    if (form.nameError != null ||
        form.phoneError != null ||
        form.emailError != null) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(idolApiProvider)
          .catalog
          .postIdolCatalogSubscribeToProductWithData(
            productId: widget.productId,
            body: ProductSubscribeDataRequest(
              name: form.name,
              phone: form.phone,
              email: form.email,
              fullFilled: true,
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } on DioException catch (error) {
      if (!mounted) return;
      final failure = apiFailure(error);
      setState(() {
        _saving = false;
        _nameError = failure.fields['name'];
        _phoneError = failure.fields['phone'];
        _emailError = failure.fields['email'];
        _formError = failure.fields.isEmpty ? failure.message : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(cityProvider).name;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: SheetPage(
        title: AppText.notifyArrival,
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.s40,
            AppSpacing.s16,
            AppSpacing.s40,
            AppSpacing.s16 + bottom,
          ),
          children: [
            Text(
              AppText.stockNotice(widget.sizeName, city),
              style: AppTextStyles.textS,
            ),
            const SizedBox(height: AppSpacing.s16),
            _Field(
              icon: 'assets/icons/profile_user.svg',
              hint: AppText.yourName,
              controller: _name,
              error: _nameError,
              capitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.s8),
            _CityField(name: city, onTap: () => showCities(context)),
            const SizedBox(height: AppSpacing.s8),
            _Field(
              icon: 'assets/icons/profile_phone.svg',
              hint: AppText.phoneNumber,
              controller: _phone,
              error: _phoneError,
              keyboard: TextInputType.phone,
              onChanged: _onPhone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.s8),
            _Field(
              icon: 'assets/icons/profile_mail.svg',
              hint: AppText.email,
              controller: _email,
              error: _emailError,
              keyboard: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppButton(
              label: AppText.subscribe,
              expand: true,
              small: true,
              loading: _saving,
              onPressed: _saving ? null : _submit,
            ),
            if (_formError != null) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(
                _formError!,
                textAlign: TextAlign.center,
                style: AppTextStyles.textS.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            const _Consent(),
          ],
        ),
      ),
    );
  }
}

class _CityField extends StatelessWidget {
  const _CityField({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _Line(
        icon: 'assets/icons/profile_pin.svg',
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.textS,
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.icon,
    required this.hint,
    required this.controller,
    this.error,
    this.keyboard,
    this.onChanged,
    this.capitalization = TextCapitalization.none,
    this.textInputAction,
  });

  final String icon;
  final String hint;
  final TextEditingController controller;
  final String? error;
  final TextInputType? keyboard;
  final ValueChanged<String>? onChanged;
  final TextCapitalization capitalization;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Line(
          icon: icon,
          child: TextField(
            controller: controller,
            keyboardType: keyboard,
            textCapitalization: capitalization,
            textInputAction: textInputAction,
            onChanged: onChanged,
            style: AppTextStyles.textS,
            cursorColor: AppColors.textPrimary,
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: AppTextStyles.textS.copyWith(
                color: AppColors.textPrimaryDisabled,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            error!,
            style: AppTextStyles.textS.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.child});

  final String icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.controlSecondary)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            SvgPicture.asset(icon, width: 16, height: 16),
            const SizedBox(width: AppSpacing.s8),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _Consent extends StatefulWidget {
  const _Consent();

  @override
  State<_Consent> createState() => _ConsentState();
}

class _ConsentState extends State<_Consent> {
  late final _offer = TapGestureRecognizer()
    ..onTap = () => _page(AppText.offer, '/offer/');
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => _page(AppText.privacy, '/privacy-policy/');

  @override
  void dispose() {
    _offer.dispose();
    _privacy.dispose();
    super.dispose();
  }

  void _page(String title, String path) {
    context.push(
      Uri(
        path: '/webview',
        queryParameters: {'title': title, 'path': path},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.textS.copyWith(color: AppColors.textSecondary);
    final link = style.copyWith(decoration: TextDecoration.underline);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: AppText.consentLead),
          TextSpan(text: AppText.offerTerms, style: link, recognizer: _offer),
          const TextSpan(text: AppText.consentMid),
          TextSpan(
            text: AppText.privacyTerms,
            style: link,
            recognizer: _privacy,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
