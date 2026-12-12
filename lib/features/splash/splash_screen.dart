import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/photo_ink.dart';
import '../home/presentation/home_controller.dart';

/// Cover 33:333 is 1280×800 with the mark at 525×166.
const splashLogoWidthOf = 525 / 1280;
const splashLogoAspect = 166 / 525;

/// Home is still loading after this, so the splash steps aside.
const splashTimeout = Duration(seconds: 5);

/// Android reports `/` on a normal launch, so [initialLocation] alone never wins.
bool splashSeen = false;
String? splashAfter;

String? splashRedirect(Uri uri) {
  if (splashSeen || uri.path == '/splash') return null;
  splashAfter = uri.toString();
  return '/splash';
}

void completeSplash(BuildContext context) {
  if (splashSeen || !context.mounted) return;
  splashSeen = true;
  final next = splashAfter;
  splashAfter = null;
  context.go(next == null || next == '/splash' ? '/' : next);
}

const _splashStyle = SystemUiOverlayStyle(
  statusBarColor: AppColors.textPrimary,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: AppColors.textPrimary,
  systemNavigationBarIconBrightness: Brightness.light,
);

const _appStyle = SystemUiOverlayStyle(
  statusBarColor: AppColors.backgroundBase,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: AppColors.backgroundBase,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timeout;
  Timer? _leave;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(_splashStyle);
    _timeout = Timer(splashTimeout, () {
      if (!mounted) return;
      completeSplash(context);
    });
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _leave?.cancel();
    SystemChrome.setSystemUIOverlayStyle(_appStyle);
    super.dispose();
  }

  void _armLeave() {
    if (splashSeen || _leave != null) return;
    _leave = Timer(const Duration(milliseconds: 1), () {
      if (!mounted) return;
      completeSplash(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(homeProvider, (_, next) {
      if (next.hasValue || next.hasError) _armLeave();
    });
    return const ColoredBox(
      color: AppColors.textPrimary,
      child: SizedBox.expand(child: Center(child: _SplashLogo())),
    );
  }
}

class _SplashLogo extends StatelessWidget {
  const _SplashLogo();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * splashLogoWidthOf;
    return SvgPicture.asset(
      'assets/icons/splash_logo.svg',
      key: const Key('splash-logo'),
      width: width,
      height: width * splashLogoAspect,
      colorFilter: photoInkFilter(AppColors.textInversion),
    );
  }
}
