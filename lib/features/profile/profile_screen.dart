import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/loyalty/models/customer_info_response.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../web_pages.dart';
import '../product/product_info.dart';
import 'profile_controller.dart';

/// Phone from the original profile. The Telegram address is not in the project.
const supportPhone = 'tel:+78007008446';
const supportMail = 'mailto:help@idol.ru';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cabinet = ref.watch(cabinetProvider);
    final cityName = ref.watch(cityProvider).name;
    return ColoredBox(
      color: AppColors.backgroundBase,
      child: SafeArea(
        bottom: false,
        child: cabinet.when(
          skipLoadingOnReload: true,
          loading: () => const Column(
            children: [
              _Bar(AppText.cabinet),
              Expanded(child: Center(child: AppLoader())),
            ],
          ),
          error: (error, _) => Column(
            children: [
              const _Bar(AppText.cabinet),
              Expanded(
                child: AppErrorState(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(cabinetProvider),
                ),
              ),
            ],
          ),
          data: (value) => ProfileView(
            cabinet: value,
            cityName: cityName,
            onCity: () => showCities(context),
            onSignIn: () => context.push('/auth'),
            onLogout: () => ref.read(cabinetProvider.notifier).logout(),
            onWeb: (title, path) =>
                context.push(profileWebLocation(title, path)),
            onRoute: context.push,
            onRefresh: () => refreshPage(
              ref,
              () => ref.refresh(cabinetProvider.future).then((_) {}),
            ),
            onExternal: (uri) {
              launchUrl(uri, mode: LaunchMode.externalApplication);
            },
          ),
        ),
      ),
    );
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.cabinet,
    required this.cityName,
    required this.onCity,
    required this.onSignIn,
    required this.onLogout,
    required this.onWeb,
    required this.onRoute,
    required this.onRefresh,
    required this.onExternal,
  });

  final Cabinet? cabinet;
  final String cityName;
  final VoidCallback onCity;
  final VoidCallback onSignIn;
  final VoidCallback onLogout;
  final void Function(String title, String path) onWeb;
  final ValueChanged<String> onRoute;
  final Future<void> Function() onRefresh;
  final ValueChanged<Uri> onExternal;

  @override
  Widget build(BuildContext context) {
    final signedIn = cabinet != null;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final inset = bottom > 0 ? bottom : AppSpacing.tabBarBottom;
    return Column(
      children: [
        _Bar(cabinet?.name ?? AppText.cabinet),
        Expanded(
          child: AppRefresh(
            onRefresh: onRefresh,
            child: ListView(
              physics: appRefreshPhysics,
              padding: EdgeInsets.only(
                bottom: AppSpacing.tabBarHeight + inset + AppSpacing.s16,
              ),
              children: [
                _Hero(
                  loyalty: cabinet?.loyalty,
                  onJoin: signedIn ? () => onRoute('/loyalty') : onSignIn,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s20,
                    AppSpacing.s16,
                    AppSpacing.s20,
                    AppSpacing.s16,
                  ),
                  child: Column(
                    children: [
                      _Section(
                        rows: [
                          _Row(profilePin, cityName, onTap: onCity),
                          if (signedIn) ...[
                            _Row(
                              profileUser,
                              AppText.personalData,
                              route: '/personal',
                            ),
                            _Row(
                              profileOrders,
                              AppText.myOrders,
                              route: '/orders',
                            ),
                            _Row(
                              profileNotification,
                              AppText.notifications,
                              route: '/notifications',
                            ),
                            _Row(
                              profileBonus,
                              AppText.loyaltyTerms,
                              webTitle: AppText.loyaltyTerms,
                            ),
                            _Row(
                              profileMail,
                              AppText.mailing,
                              route: '/mailing',
                            ),
                            _Row(profileCard, AppText.myCard, route: '/card'),
                          ],
                          _Row(
                            profileStore,
                            AppText.shops,
                            webTitle: AppText.shops,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      _Section(
                        title: AppText.helpSection,
                        rows: [
                          _Row(
                            profileDelivery,
                            AppText.deliveryAndPayment,
                            webTitle: AppText.paymentAndDelivery,
                          ),
                          _Row(
                            profileReturn,
                            AppText.exchange,
                            webTitle: AppText.exchange,
                          ),
                          _Row(
                            profileCare,
                            AppText.care,
                            webTitle: AppText.care,
                          ),
                          _Row(
                            profileBrand,
                            AppText.aboutCompany,
                            webTitle: AppText.brand,
                          ),
                          _Row(
                            profileDoc,
                            AppText.giftCardRules,
                            webTitle: AppText.giftCardRules,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      _Section(
                        title: AppText.contactsSection,
                        rows: [
                          _Row(
                            profileTelegram,
                            signedIn ? AppText.telegramShort : AppText.telegram,
                            chevron: false,
                          ),
                          _Row(
                            profilePhone,
                            AppText.callPhone,
                            external: Uri.parse(supportPhone),
                            chevron: false,
                          ),
                          _Row(
                            profileMail,
                            AppText.writeMail,
                            external: Uri.parse(supportMail),
                            chevron: false,
                          ),
                        ],
                      ),
                      if (signedIn) const SizedBox(height: AppSpacing.s16),
                      if (signedIn)
                        AppButton(
                          label: AppText.logout,
                          view: AppButtonView.secondary,
                          small: true,
                          expand: true,
                          icon: SvgPicture.asset(profileLogout),
                          onPressed: onLogout,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.loyalty, required this.onJoin});

  final CustomerInfoResponse? loyalty;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final card = loyalty;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: SizedBox(
        height: AppSpacing.loyaltyHeight,
        child: card == null
            ? _Join(onJoin: onJoin)
            : Center(child: _LoyaltyCard(card)),
      ),
    );
  }
}

class _Join extends StatelessWidget {
  const _Join({required this.onJoin});

  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          'assets/icons/logo.svg',
          width: 90,
          height: 30,
          colorFilter: const ColorFilter.mode(
            AppColors.textPrimary,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        const SizedBox(
          width: 250,
          child: Text(
            AppText.loyaltyPrompt,
            textAlign: TextAlign.center,
            style: AppTextStyles.textS,
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        AppButton(label: AppText.signIn, small: true, onPressed: onJoin),
      ],
    );
  }
}

class _LoyaltyCard extends StatelessWidget {
  const _LoyaltyCard(this.info);

  final CustomerInfoResponse info;

  @override
  Widget build(BuildContext context) {
    final charge = info.charge;
    final percent = charge == charge.roundToDouble()
        ? charge.round().toString()
        : charge.toString();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.loyaltyCard,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40181818),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: SizedBox(
        width: AppSpacing.loyaltyWidth,
        height: AppSpacing.loyaltyHeight,
        child: Stack(
          children: [
            Positioned(
              left: AppSpacing.s24,
              top: AppSpacing.loyaltyHeight / 2 - 65,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(percent, style: AppTextStyles.loyaltyPercent),
                  Text('%', style: AppTextStyles.loyaltyPercentMark),
                ],
              ),
            ),
            Positioned(
              left: AppSpacing.s24,
              top: AppSpacing.loyaltyHeight / 2 + 42,
              child: Text(
                formatPoints(info.points),
                style: AppTextStyles.loyaltyPoints,
              ),
            ),
            Positioned(
              right: AppSpacing.s20,
              top: (AppSpacing.loyaltyHeight - AppSpacing.loyaltyQr) / 2,
              width: AppSpacing.loyaltyQr,
              height: AppSpacing.loyaltyQr,
              child: QrImageView(
                data: info.cardNumber,
                padding: EdgeInsets.zero,
                backgroundColor: AppColors.loyaltyCard,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.textPrimary,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.textPrimary,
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
  const _Bar(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.navBarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Center(
          child: Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.textM.copyWith(
              height: 16 / 12,
              fontVariations: const [FontVariation.weight(500)],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({this.title, required this.rows});

  final String? title;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s20),
              child: Text(
                title!.toUpperCase(),
                style: AppTextStyles.textS.copyWith(
                  fontVariations: const [FontVariation.weight(600)],
                ),
              ),
            ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s20),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(
    this.icon,
    this.label, {
    this.webTitle,
    this.route,
    this.external,
    this.onTap,
    this.chevron = true,
  });

  final String icon;
  final String label;
  final String? webTitle;
  final String? route;
  final Uri? external;
  final VoidCallback? onTap;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    var action = onTap;
    if (action == null) {
      final view = context.findAncestorWidgetOfExactType<ProfileView>()!;
      final pageTitle = webTitle;
      if (pageTitle != null) {
        final path = webPages
            .firstWhere((page) => page.title == pageTitle)
            .path;
        action = () => view.onWeb(label, path);
      } else if (route != null) {
        final route = this.route!;
        action = () => view.onRoute(route);
      } else if (external != null) {
        final external = this.external!;
        action = () => view.onExternal(external);
      }
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: action,
      child: Row(
        children: [
          SizedBox.square(
            dimension: AppSpacing.s16,
            child: Center(child: SvgPicture.asset(icon)),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(label.toUpperCase(), style: AppTextStyles.textS),
          ),
          if (chevron) SvgPicture.asset('assets/icons/profile_chevron.svg'),
        ],
      ),
    );
  }
}

const profilePin = 'assets/icons/profile_pin.svg';
const profileUser = 'assets/icons/profile_user.svg';
const profileOrders = 'assets/icons/profile_orders.svg';
const profileNotification = 'assets/icons/profile_notification.svg';
const profileBonus = 'assets/icons/profile_bonus.svg';
const profileMail = 'assets/icons/profile_mail.svg';
const profileCard = 'assets/icons/profile_card.svg';
const profileStore = 'assets/icons/profile_store.svg';
const profileDelivery = 'assets/icons/profile_delivery.svg';
const profileReturn = 'assets/icons/profile_return.svg';
const profileCare = 'assets/icons/profile_care.svg';
const profileBrand = 'assets/icons/profile_brand.svg';
const profileDoc = 'assets/icons/profile_doc.svg';
const profileTelegram = 'assets/icons/profile_telegram.svg';
const profilePhone = 'assets/icons/profile_phone.svg';
const profileLogout = 'assets/icons/profile_logout.svg';
