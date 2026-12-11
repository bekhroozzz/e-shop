import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_loader.dart';
import '../../web_pages.dart';
import 'fitting.dart';

/// Login, then the try-on sheet. A guest comes back here after auth.
Future<void> startFitting(
  BuildContext context,
  WidgetRef ref,
  String code, {
  VoidCallback? onAdd,
}) async {
  final jwt = await ref.read(apiSessionProvider).readJwt();
  if (!context.mounted) return;
  if (jwt == null || jwt.isEmpty) {
    final ok = await context.push<bool>('/auth');
    if (ok != true || !context.mounted) return;
  }
  final opened = await ref.read(fittingProvider.notifier).open(code);
  if (!opened || !context.mounted) {
    if (opened) ref.read(fittingProvider.notifier).close();
    return;
  }
  await _present(context, ref, onAdd: onAdd);
}

Future<void> openFittingResult(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onAdd,
}) async {
  if (!ref.read(fittingProvider.notifier).reopen()) return;
  if (!context.mounted) return;
  await _present(context, ref, onAdd: onAdd);
}

Future<void> _present(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onAdd,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundBase,
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    builder: (context) => FittingSheet(onAdd: onAdd),
  );
  if (context.mounted) ref.read(fittingProvider.notifier).close();
}

/// Shown on the product page when a generation finishes after the sheet closed.
class FitToast extends StatelessWidget {
  const FitToast({
    super.key,
    required this.message,
    required this.onSee,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onSee;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final ready = message == AppText.fittingReady;
    return Material(
      color: AppColors.backgroundBase,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s12,
          AppSpacing.s12,
          0,
        ),
        child: Row(
          children: [
            Expanded(child: Text(message, style: AppTextStyles.textS)),
            if (ready)
              TextButton(
                onPressed: onSee,
                child: Text(
                  AppText.fittingSee.toUpperCase(),
                  style: AppTextStyles.textS.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close, size: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class FittingSheet extends ConsumerWidget {
  const FittingSheet({super.key, this.onAdd});

  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fit = ref.watch(fittingProvider);
    final height = MediaQuery.sizeOf(context).height * 0.92;
    return SizedBox(
      height: height,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, size: 20),
            ),
          ),
          Expanded(child: _Body(fit: fit)),
          _Footer(fit: fit, onAdd: onAdd),
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.fit});

  final FittingState fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (fit.step == FitStep.boot) {
      return const _Message(
        title: AppText.fittingLoading,
        text: AppText.fittingLoadingHint,
        busy: true,
      );
    }
    if (fit.step == FitStep.upload) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(40, 0, 40, AppSpacing.s24),
        child: Column(
          children: [
            Text(
              AppText.fittingLead,
              textAlign: TextAlign.center,
              style: AppTextStyles.textS,
            ),
            SizedBox(height: AppSpacing.s12),
            Expanded(child: ColoredBox(color: AppColors.backgroundSecondary)),
          ],
        ),
      );
    }
    if (fit.error.isNotEmpty &&
        (fit.step == FitStep.create ||
            fit.step == FitStep.preview ||
            fit.step == FitStep.processing)) {
      return _Message(title: fit.error, text: '');
    }
    if (fit.step == FitStep.processing) {
      return const _Message(
        title: AppText.fittingMaking,
        text: '${AppText.fittingMakingHint}\n${AppText.fittingNotStored}',
        busy: true,
      );
    }
    final bytes = fit.step == FitStep.result ? fit.result : fit.preview;
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 0, 40, AppSpacing.s20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: AppColors.backgroundSecondary),
          if (bytes != null) Image.memory(bytes, fit: BoxFit.cover),
          if (fit.step == FitStep.preview || fit.step == FitStep.create)
            Positioned(
              right: AppSpacing.s8,
              bottom: AppSpacing.s8,
              child: IconButton(
                onPressed: () => _choosePhoto(context, ref),
                icon: const Icon(Icons.photo_camera_outlined, size: 24),
              ),
            ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, required this.text, this.busy = false});

  final String title;
  final String text;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (busy) ...[
            const AppLoader(),
            const SizedBox(height: AppSpacing.s16),
          ],
          Text(
            title.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppTextStyles.buttonS,
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.textS.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Footer extends ConsumerWidget {
  const _Footer({required this.fit, this.onAdd});

  final FittingState fit;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(fittingProvider.notifier);
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget button(
      String label,
      VoidCallback? action, {
      bool secondary = false,
    }) {
      return AppButton(
        label: label,
        expand: true,
        view: secondary ? AppButtonView.secondary : AppButtonView.primary,
        loading: fit.busy,
        onPressed: action,
      );
    }

    Widget? child;
    if (fit.step == FitStep.upload) {
      child = Column(
        children: [
          const _Consent(),
          const SizedBox(height: AppSpacing.s12),
          button(
            AppText.fittingUpload,
            fit.agreed ? () => _choosePhoto(context, ref) : null,
          ),
        ],
      );
    } else if (fit.step == FitStep.create && fit.error.isEmpty) {
      child = button(
        AppText.fittingContinue,
        fit.photo == null ? null : notifier.submit,
      );
    } else if (fit.step == FitStep.preview && fit.error.isEmpty) {
      child = button(AppText.tryOn, notifier.tryOn);
    } else if (fit.error.isNotEmpty &&
        (fit.step == FitStep.create || fit.step == FitStep.processing)) {
      child = button(AppText.fittingRetry, notifier.retry, secondary: true);
    } else if (fit.error.isNotEmpty && fit.step == FitStep.preview) {
      child = button(AppText.fittingUpload, () => _choosePhoto(context, ref));
    } else if (fit.step == FitStep.result && onAdd != null) {
      child = button(AppText.addToCart, () {
        Navigator.of(context).pop();
        onAdd!();
      });
    }
    if (child == null) return SizedBox(height: bottom);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s16,
        AppSpacing.s20,
        bottom > AppSpacing.s20 ? bottom : AppSpacing.s20,
      ),
      child: child,
    );
  }
}

class _Consent extends ConsumerStatefulWidget {
  const _Consent();

  @override
  ConsumerState<_Consent> createState() => _ConsentState();
}

class _ConsentState extends ConsumerState<_Consent> {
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
    final fit = ref.watch(fittingProvider);
    final style = AppTextStyles.textS.copyWith(color: AppColors.textSecondary);
    final link = style.copyWith(decoration: TextDecoration.underline);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: fit.agreed,
            onChanged: (value) =>
                ref.read(fittingProvider.notifier).agree(value == true),
            activeColor: AppColors.controlPrimary,
            side: const BorderSide(color: AppColors.controlBorder),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: style,
              children: [
                const TextSpan(text: AppText.consentLead),
                TextSpan(
                  text: AppText.offerTerms,
                  style: link,
                  recognizer: _offer,
                ),
                const TextSpan(text: AppText.consentMid),
                TextSpan(
                  text: AppText.privacyTerms,
                  style: link,
                  recognizer: _privacy,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> _choosePhoto(BuildContext context, WidgetRef ref) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    useRootNavigator: true,
    backgroundColor: AppColors.backgroundBase,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s20,
        AppSpacing.s20,
        MediaQuery.paddingOf(context).bottom + AppSpacing.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppText.fittingOther.toUpperCase(), style: AppTextStyles.textM),
          const SizedBox(height: AppSpacing.s16),
          AppButton(
            label: AppText.fittingFromGallery,
            expand: true,
            onPressed: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
          const SizedBox(height: AppSpacing.s8),
          AppButton(
            label: AppText.fittingFromCamera,
            expand: true,
            view: AppButtonView.secondary,
            onPressed: () => Navigator.of(context).pop(ImageSource.camera),
          ),
        ],
      ),
    ),
  );
  if (source == null) return;
  final file = await ImagePicker().pickImage(source: source);
  if (file == null) return;
  final bytes = await file.readAsBytes();
  await ref.read(fittingProvider.notifier).usePhoto(bytes, file.name);
}

/// White link over the gallery. Hidden once the limit check says no.
class TryOnLink extends ConsumerStatefulWidget {
  const TryOnLink({
    super.key,
    required this.code,
    required this.onPressed,
    this.color = AppColors.textInversion,
  });

  final String code;
  final VoidCallback onPressed;
  final Color color;

  @override
  ConsumerState<TryOnLink> createState() => _TryOnLinkState();
}

class _TryOnLinkState extends ConsumerState<TryOnLink> {
  var _show = false;

  @override
  void initState() {
    super.initState();
    _limit();
  }

  Future<void> _limit() async {
    var logged = false;
    try {
      final jwt = await ref.read(apiSessionProvider).readJwt();
      logged = jwt != null && jwt.isNotEmpty;
      final response = await ref
          .read(dioProvider)
          .get<Object>(
            '/api/fitting/limit-status',
            queryParameters: {'productCode': widget.code},
          );
      final body = response.data;
      if (!mounted) return;
      setState(() => _show = body is Map && body['available'] == true);
    } catch (_) {
      // A guest still sees the button; login is asked on tap. A logged-in
      // failure hides it, same as the site.
      if (!mounted) return;
      setState(() => _show = !logged);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    return TextButton(
      onPressed: widget.onPressed,
      style: TextButton.styleFrom(
        foregroundColor: widget.color,
        minimumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      ),
      child: Text(
        AppText.tryOn.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: widget.color,
          fontVariations: const [FontVariation.weight(500)],
          decoration: TextDecoration.underline,
          decorationColor: widget.color,
        ),
      ),
    );
  }
}
