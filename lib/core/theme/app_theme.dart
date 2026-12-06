import 'package:material_ui/material_ui.dart';

/// Tokens from the Figma UIKIT page.
/// Colors, type, and spacing are the named variables.
/// Buttons, inputs, chips, cards, and sheets are square.
/// The only radius is the sheet scrollbar. The only shadow is the sheet's top shadow.
abstract final class AppColors {
  static const backgroundBase = Color(0xFFFFFFFF);
  static const backgroundSecondary = Color(0xFFF9F9F9);
  static const backgroundDisabled = Color(0xFFF9F9F9);

  /// Figma `#fe2c2c0d` is RRGGBBAA, about 5% red.
  static const backgroundError = Color(0x0DFE2C2C);

  static const textPrimary = Color(0xFF181818);
  static const textPrimaryHover = Color(0xFF464646);
  static const textPrimaryDisabled = Color(0xFFBABABA);
  static const textSecondary = Color(0xFF8C8C8C);
  static const textSecondaryHover = Color(0xFFA3A3A3);
  static const textSecondaryDisabled = Color(0xFFBABABA);
  static const textInversion = Color(0xFFFFFFFF);
  static const textInversionHover = Color(0xFFE8E8E8);
  static const textInversionDisabled = Color(0xFFE8E8E8);

  static const controlPrimary = Color(0xFF181818);
  static const controlPrimaryHover = Color(0xFF2F2F2F);
  static const controlPrimaryDisabled = Color(0xFFBABABA);
  static const controlSecondary = Color(0xFF5E5E5E);
  static const controlSecondaryHover = Color(0xFF747474);
  static const controlSecondaryDisabled = Color(0xFFD1D1D1);
  static const controlTertiary = Color(0xFFE8E8E8);
  static const controlTertiaryHover = Color(0xFFD1D1D1);
  static const controlTertiaryDisabled = Color(0xFFD1D1D1);
  static const controlInversion = Color(0xFFFFFFFF);
  static const controlInversionHover = Color(0xFFE8E8E8);
  static const controlInversionDisabled = Color(0xFFE8E8E8);
  static const controlBorder = Color(0xFFE8E8E8);
  static const controlBorderHover = Color(0xFFBABABA);

  static const success = Color(0xFF3CB63A);
  static const warning = Color(0xFFFA9723);
  static const error = Color(0xFFFE2C2C);

  /// Text-link hover on the Typography frame. Not on the Colors board.
  static const link = Color(0xFF322CFE);
  static const linkPressed = Color(0xFF2B26D9);

  /// Floating tab bar. Not on the Colors board.
  static const tabBar = Color(0x80000000);
  static const tabSelected = Color(0xB3FFFFFF);
  static const tabSelectedBorder = Color(0x66FFFFFF);

  /// Loyalty card fill on the profile frame. Not on the Colors board.
  static const loyaltyCard = Color(0xFFF3F3F3);

  /// Top scrim on the home hero. From the first-screen frame.
  static const heroScrim = Color(0xFF0D2F30);
  static const heroScrimClear = Color(0x000D2F30);

  /// Wash over a checkout product that cannot ship. Frame `#efefef` at 60%.
  static const imageWash = Color(0x99EFEFEF);
}

abstract final class AppSpacing {
  /// Vertical inset of the product label. Not a named spacing variable.
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
  static const s40 = 40.0;

  /// Floating tab bar from the redesign frame (pill 280×48, icons 24).
  static const tabBarWidth = 280.0;
  static const tabBarHeight = 48.0;
  static const tabIcon = 24.0;

  /// Pill-to-screen-edge gap on the 402×874 frame. The home indicator
  /// sits inside this gap, so use the larger of this and the safe area.
  static const tabBarBottom = 31.0;

  /// Home frame sizes that are not spacing variables.
  static const navBarHeight = 54.0;
  static const menuGap = 30.0;
  static const heroScrimHeight = 213.0;
  static const bannerHeight = 480.0;
  static const heroAspect = 402 / 874;

  /// Home slides are drawn on a 390-wide frame.
  static const homeFrame = 390.0;
  static const homeHero = 620.0;
  static const homeBand = 340.0;
  static const homeStory = 520.0;
  static const homePortrait = 350.0;
  static const homeArrowTop = 240.0;
  static const homeArrowInset = 10.0;
  static const homeLookAspect = 149 / 240;
  static const homePaddedAspect = 177 / 300;
  static const productCardWidth = 194.0;

  /// Catalog-tab cards on the 1080-wide original (429×519 px).
  static const menuCardWidth = 155.0;
  static const menuCardHeight = 187.0;
  static const menuLabelWidth = 140.0;

  /// Checkout radio card and the product thumb on that frame.
  static const checkoutCard = 150.0;
  static const checkoutThumbW = 68.0;
  static const checkoutThumbH = 90.0;

  /// Order-list photo on the site list, 46×64.
  static const orderThumbW = 46.0;
  static const orderThumbH = 64.0;

  /// Loyalty card on the profile frame.
  static const loyaltyWidth = 300.0;
  static const loyaltyHeight = 180.0;
  static const loyaltyQr = 140.0;
}

abstract final class AppRadius {
  static const none = 0.0;
  static const scroll = 4.0;
  static const tabBar = 40.0;
  static const tabItem = 30.0;
  static const card = 16.0;
}

abstract final class AppShadows {
  /// Figma effect Shadow-Top on the sheet.
  static const top = <BoxShadow>[
    BoxShadow(color: Color(0x08000000), offset: Offset(0, -1), blurRadius: 2),
    BoxShadow(color: Color(0x05000000), offset: Offset(0, -2), blurRadius: 4),
    BoxShadow(color: Color(0x05000000), offset: Offset(0, -10), blurRadius: 16),
    BoxShadow(color: Color(0x05000000), offset: Offset(0, -4), blurRadius: 8),
  ];

  /// Figma effect Shadow-Bottom on an open select list.
  static const bottom = <BoxShadow>[
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x05000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x05000000), offset: Offset(0, 10), blurRadius: 16),
    BoxShadow(color: Color(0x05000000), offset: Offset(0, 4), blurRadius: 8),
  ];
}

abstract final class AppTextStyles {
  static const family = 'Montserrat';

  static const h1 = TextStyle(
    fontFamily: family,
    fontSize: 20,
    height: 24 / 20,
    fontVariations: [FontVariation.weight(700)],
    color: AppColors.textPrimary,
  );
  static const h2 = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 20 / 16,
    fontVariations: [FontVariation.weight(700)],
    color: AppColors.textPrimary,
  );
  static const h3 = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 18 / 14,
    fontVariations: [FontVariation.weight(700)],
    color: AppColors.textPrimary,
  );

  static const caption = TextStyle(
    fontFamily: family,
    fontSize: 8,
    height: 12 / 8,
    fontVariations: [FontVariation.weight(400)],
    color: AppColors.textSecondary,
  );
  static const textS = TextStyle(
    fontFamily: family,
    fontSize: 10,
    height: 16 / 10,
    fontVariations: [FontVariation.weight(400)],
    color: AppColors.textPrimary,
  );
  static const textM = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 18 / 12,
    fontVariations: [FontVariation.weight(400)],
    color: AppColors.textPrimary,
  );
  static const textMSemibold = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 18 / 12,
    fontVariations: [FontVariation.weight(600)],
    color: AppColors.textPrimary,
  );
  static const textL = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 20 / 14,
    fontVariations: [FontVariation.weight(400)],
    color: AppColors.textPrimary,
  );
  static const textLMedium = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 20 / 14,
    fontVariations: [FontVariation.weight(500)],
    color: AppColors.textPrimary,
  );

  /// Figma Card/Name XS on the catalog grid.
  static const cardNameXs = TextStyle(
    fontFamily: family,
    fontSize: 8,
    height: 10 / 8,
    fontVariations: [FontVariation.weight(400)],
    color: AppColors.textPrimary,
  );
  static const cardNameS = TextStyle(
    fontFamily: family,
    fontSize: 10,
    height: 12 / 10,
    fontVariations: [FontVariation.weight(400)],
    color: AppColors.textPrimary,
  );
  static const cardNameM = TextStyle(
    fontFamily: family,
    fontSize: 11,
    height: 16 / 11,
    fontVariations: [FontVariation.weight(500)],
    color: AppColors.textPrimary,
  );

  /// Vertical slide label beside the home chevron. 11 / 18, regular.
  static const slideLabel = TextStyle(
    fontFamily: family,
    fontSize: 11,
    height: 18 / 11,
    fontVariations: [FontVariation.weight(400)],
    color: AppColors.textPrimary,
  );
  static const cardPrice = cardNameS;
  static const cardPriceOld = TextStyle(
    fontFamily: family,
    fontSize: 10,
    height: 12 / 10,
    fontVariations: [FontVariation.weight(400)],
    color: AppColors.textPrimaryDisabled,
    decoration: TextDecoration.lineThrough,
  );
  static const cardLabel = TextStyle(
    fontFamily: family,
    fontSize: 9,
    height: 10 / 9,
    fontVariations: [FontVariation.weight(600)],
    color: AppColors.textPrimary,
  );

  static const buttonS = TextStyle(
    fontFamily: family,
    fontSize: 10,
    height: 16 / 10,
    fontVariations: [FontVariation.weight(500)],
    color: AppColors.textPrimary,
  );

  /// Figma letter spacing is 2% of 12px.
  static const buttonM = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.24,
    fontVariations: [FontVariation.weight(500)],
    color: AppColors.textPrimary,
  );
  static const loyaltyPercent = TextStyle(
    fontFamily: family,
    fontSize: 30,
    height: 24 / 30,
    letterSpacing: 1.8,
    fontVariations: [FontVariation.weight(300)],
    color: AppColors.controlPrimary,
  );
  static const loyaltyPercentMark = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 18 / 12,
    letterSpacing: 0.72,
    fontVariations: [FontVariation.weight(600)],
    color: AppColors.controlPrimary,
  );
  static const loyaltyPoints = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 24 / 16,
    fontVariations: [FontVariation.weight(700)],
    color: AppColors.textPrimary,
  );

  static const buttonL = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 24 / 12,
    letterSpacing: 0.24,
    fontVariations: [FontVariation.weight(500)],
    color: AppColors.textInversion,
  );
}

abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.light(
      primary: AppColors.controlPrimary,
      onPrimary: AppColors.textInversion,
      secondary: AppColors.controlSecondary,
      onSecondary: AppColors.textInversion,
      error: AppColors.error,
      onError: AppColors.textInversion,
      surface: AppColors.backgroundBase,
      onSurface: AppColors.textPrimary,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTextStyles.family,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.backgroundBase,
      textTheme: const TextTheme(
        headlineSmall: AppTextStyles.h1,
        titleLarge: AppTextStyles.h2,
        titleMedium: AppTextStyles.h3,
        bodyLarge: AppTextStyles.textL,
        bodyMedium: AppTextStyles.textM,
        bodySmall: AppTextStyles.textS,
        labelLarge: AppTextStyles.buttonL,
      ),
    );
  }
}
