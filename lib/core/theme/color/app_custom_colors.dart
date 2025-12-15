import 'package:flutter/material.dart';

/// AppCustomColors - This class contains the color palette for the app.
@immutable
class AppCustomColors extends ThemeExtension<AppCustomColors> {
  const AppCustomColors({
    required this.transparent,
    required this.primary,
    required this.primaryLight,
    required this.primarySurface3,
    required this.primarySurface2,
    required this.primarySurface1,
    required this.surfaceLight,
    required this.surfaceAlternate,
    required this.surfaceAlternate2,
    required this.surfaceLightDisable,
    required this.surfaceAccent,
    required this.surfaceAccent2,
    required this.buttonBase,
    required this.buttonHover,
    required this.buttonHover2,
    required this.buttonPressed,
    required this.buttonDisable,
    required this.buttonAlternate,
    required this.buttonAlternateHover2,
    required this.buttonAlternateDisable2,
    required this.buttonTertiaryBase,
    required this.buttonTertiaryHover,
    required this.buttonTertiaryPressed,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisable,
    required this.iconPrimary,
    required this.iconAlternate,
    required this.iconSecondary,
    required this.iconDisabled,
    required this.iconAccent,
    required this.iconHover,
    required this.iconAccent2,
    required this.grey100,
    required this.grey200,
    required this.grey300,
    required this.grey400,
    required this.grey500,
    required this.grey600,
    required this.grey700,
    required this.grey800,
    required this.grey900,
    required this.grey1000,
    required this.strokeBase,
    required this.strokeAlternate,
    required this.strokeDisable,
    required this.strokePrimary,
    required this.errorBase,
    required this.errorDark,
    required this.errorAlternate,
    required this.errorDisable,
    required this.successBase,
    required this.successDark,
    required this.successAlternate,
    required this.successDisable,
    required this.warningBase,
    required this.warningDark,
    required this.warningAlternate,
    required this.warningDisable,
    required this.background,
    required this.chipBase,
    required this.chipAlternate,
    required this.chipDisable,
  });

  final Color transparent;
  final Color primary;
  final Color primaryLight;
  final Color primarySurface3;
  final Color primarySurface2;
  final Color primarySurface1;
  final Color surfaceLight;
  final Color surfaceAlternate;
  final Color surfaceAlternate2;
  final Color surfaceLightDisable;
  final Color surfaceAccent;
  final Color surfaceAccent2;
  final Color buttonBase;
  final Color buttonHover;
  final Color buttonHover2;
  final Color buttonPressed;
  final Color buttonDisable;
  final Color buttonAlternate;
  final Color buttonAlternateHover2;
  final Color buttonAlternateDisable2;
  final Color buttonTertiaryBase;
  final Color buttonTertiaryHover;
  final Color buttonTertiaryPressed;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisable;
  final Color iconPrimary;
  final Color iconAlternate;
  final Color iconSecondary;
  final Color iconDisabled;
  final Color iconAccent;
  final Color iconHover;
  final Color iconAccent2;
  final Color grey100;
  final Color grey200;
  final Color grey300;
  final Color grey400;
  final Color grey500;
  final Color grey600;
  final Color grey700;
  final Color grey800;
  final Color grey900;
  final Color grey1000;

  final Color strokeBase;
  final Color strokeAlternate;
  final Color strokeDisable;
  final Color strokePrimary;
  final Color errorBase;
  final Color errorDark;
  final Color errorAlternate;
  final Color errorDisable;
  final Color successBase;
  final Color successDark;
  final Color successAlternate;
  final Color successDisable;
  final Color warningBase;
  final Color warningDark;
  final Color warningAlternate;
  final Color warningDisable;
  final Color background;
  final Color chipBase;
  final Color chipAlternate;
  final Color chipDisable;

  @override
  AppCustomColors copyWith({
    Color? transparent,
    Color? primary,
    Color? primaryLight,
    Color? primarySurface3,
    Color? primarySurface2,
    Color? primarySurface1,
    Color? surfaceLight,
    Color? surfaceAlternate,
    Color? surfaceAlternate2,
    Color? surfaceLightDisable,
    Color? surfaceAccent,
    Color? surfaceAccent2,
    Color? buttonBase,
    Color? buttonHover,
    Color? buttonHover2,
    Color? buttonPressed,
    Color? buttonDisable,
    Color? buttonAlternate,
    Color? buttonAlternateHover2,
    Color? buttonAlternateDisable2,
    Color? buttonTertiaryBase,
    Color? buttonTertiaryHover,
    Color? buttonTertiaryPressed,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisable,
    Color? iconPrimary,
    Color? iconAlternate,
    Color? iconSecondary,
    Color? iconDisabled,
    Color? iconAccent,
    Color? iconHover,
    Color? iconAccent2,
    Color? grey100,
    Color? grey200,
    Color? grey300,
    Color? grey400,
    Color? grey500,
    Color? grey600,
    Color? grey700,
    Color? grey800,
    Color? grey900,
    Color? grey1000,
    Color? strokeBase,
    Color? strokeAlternate,
    Color? strokeDisable,
    Color? strokePrimary,
    Color? errorBase,
    Color? errorDark,
    Color? errorAlternate,
    Color? errorDisable,
    Color? successBase,
    Color? successDark,
    Color? successAlternate,
    Color? successDisable,
    Color? warningBase,
    Color? warningDark,
    Color? warningAlternate,
    Color? warningDisable,
    Color? background,
    Color? chipBase,
    Color? chipAlternate,
    Color? chipDisable,
  }) {
    return AppCustomColors(
      transparent: transparent ?? this.transparent,
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      primarySurface3: primarySurface3 ?? this.primarySurface3,
      primarySurface2: primarySurface2 ?? this.primarySurface2,
      primarySurface1: primarySurface1 ?? this.primarySurface1,
      surfaceLight: surfaceLight ?? this.surfaceLight,
      surfaceAlternate: surfaceAlternate ?? this.surfaceAlternate,
      surfaceAlternate2: surfaceAlternate2 ?? this.surfaceAlternate2,
      surfaceLightDisable: surfaceLightDisable ?? this.surfaceLightDisable,
      surfaceAccent: surfaceAccent ?? this.surfaceAccent,
      surfaceAccent2: surfaceAccent2 ?? this.surfaceAccent2,
      buttonBase: buttonBase ?? this.buttonBase,
      buttonHover: buttonHover ?? this.buttonHover,
      buttonHover2: buttonHover2 ?? this.buttonHover2,
      buttonPressed: buttonPressed ?? this.buttonPressed,
      buttonDisable: buttonDisable ?? this.buttonDisable,
      buttonAlternate: buttonAlternate ?? this.buttonAlternate,
      buttonAlternateHover2: buttonAlternateHover2 ?? this.buttonAlternateHover2,
      buttonAlternateDisable2: buttonAlternateDisable2 ?? this.buttonAlternateDisable2,
      buttonTertiaryBase: buttonTertiaryBase ?? this.buttonTertiaryBase,
      buttonTertiaryHover: buttonTertiaryHover ?? this.buttonTertiaryHover,
      buttonTertiaryPressed: buttonTertiaryPressed ?? this.buttonTertiaryPressed,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisable: textDisable ?? this.textDisable,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconAlternate: iconAlternate ?? this.iconAlternate,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      iconDisabled: iconDisabled ?? this.iconDisabled,
      iconAccent: iconAccent ?? this.iconAccent,
      iconHover: iconHover ?? this.iconHover,
      iconAccent2: iconAccent2 ?? this.iconAccent2,
      grey100: grey100 ?? this.grey100,
      grey200: grey200 ?? this.grey200,
      grey300: grey300 ?? this.grey300,
      grey400: grey400 ?? this.grey400,
      grey500: grey500 ?? this.grey500,
      grey600: grey600 ?? this.grey600,
      grey700: grey700 ?? this.grey700,
      grey800: grey800 ?? this.grey800,
      grey900: grey900 ?? this.grey900,
      grey1000: grey1000 ?? this.grey1000,
      strokeBase: strokeBase ?? this.strokeBase,
      strokeAlternate: strokeAlternate ?? this.strokeAlternate,
      strokeDisable: strokeDisable ?? this.strokeDisable,
      strokePrimary: strokePrimary ?? this.strokePrimary,
      errorBase: errorBase ?? this.errorBase,
      errorDark: errorDark ?? this.errorDark,
      errorAlternate: errorAlternate ?? this.errorAlternate,
      errorDisable: errorDisable ?? this.errorDisable,
      successBase: successBase ?? this.successBase,
      successDark: successDark ?? this.successDark,
      successAlternate: successAlternate ?? this.successAlternate,
      successDisable: successDisable ?? this.successDisable,
      warningBase: warningBase ?? this.warningBase,
      warningDark: warningDark ?? this.warningDark,
      warningAlternate: warningAlternate ?? this.warningAlternate,
      warningDisable: warningDisable ?? this.warningDisable,
      background: background ?? this.background,
      chipBase: chipBase ?? this.chipBase,
      chipAlternate: chipAlternate ?? this.chipAlternate,
      chipDisable: chipDisable ?? this.chipDisable,
    );
  }

  @override
  AppCustomColors lerp(ThemeExtension<AppCustomColors>? other, double t) {
    if (other is! AppCustomColors) return this;
    return AppCustomColors(
      transparent: Color.lerp(transparent, other.transparent, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primarySurface3: Color.lerp(primarySurface3, other.primarySurface3, t)!,
      primarySurface2: Color.lerp(primarySurface2, other.primarySurface2, t)!,
      primarySurface1: Color.lerp(primarySurface1, other.primarySurface1, t)!,
      surfaceLight: Color.lerp(surfaceLight, other.surfaceLight, t)!,
      surfaceAlternate: Color.lerp(surfaceAlternate, other.surfaceAlternate, t)!,
      surfaceAlternate2: Color.lerp(surfaceAlternate2, other.surfaceAlternate2, t)!,
      surfaceLightDisable: Color.lerp(surfaceLightDisable, other.surfaceLightDisable, t)!,
      surfaceAccent: Color.lerp(surfaceAccent, other.surfaceAccent, t)!,
      surfaceAccent2: Color.lerp(surfaceAccent2, other.surfaceAccent2, t)!,
      buttonBase: Color.lerp(buttonBase, other.buttonBase, t)!,
      buttonHover: Color.lerp(buttonHover, other.buttonHover, t)!,
      buttonHover2: Color.lerp(buttonHover2, other.buttonHover2, t)!,
      buttonPressed: Color.lerp(buttonPressed, other.buttonPressed, t)!,
      buttonDisable: Color.lerp(buttonDisable, other.buttonDisable, t)!,
      buttonAlternate: Color.lerp(buttonAlternate, other.buttonAlternate, t)!,
      buttonAlternateHover2: Color.lerp(buttonAlternateHover2, other.buttonAlternateHover2, t)!,
      buttonAlternateDisable2: Color.lerp(buttonAlternateDisable2, other.buttonAlternateDisable2, t)!,
      buttonTertiaryBase: Color.lerp(buttonTertiaryBase, other.buttonTertiaryBase, t)!,
      buttonTertiaryHover: Color.lerp(buttonTertiaryHover, other.buttonTertiaryHover, t)!,
      buttonTertiaryPressed: Color.lerp(buttonTertiaryPressed, other.buttonTertiaryPressed, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textDisable: Color.lerp(textDisable, other.textDisable, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconAlternate: Color.lerp(iconAlternate, other.iconAlternate, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      iconDisabled: Color.lerp(iconDisabled, other.iconDisabled, t)!,
      iconAccent: Color.lerp(iconAccent, other.iconAccent, t)!,
      iconHover: Color.lerp(iconHover, other.iconHover, t)!,
      iconAccent2: Color.lerp(iconAccent2, other.iconAccent2, t)!,
      grey100: Color.lerp(grey100, other.grey100, t)!,
      grey200: Color.lerp(grey200, other.grey200, t)!,
      grey300: Color.lerp(grey300, other.grey300, t)!,
      grey400: Color.lerp(grey400, other.grey400, t)!,
      grey500: Color.lerp(grey500, other.grey500, t)!,
      grey600: Color.lerp(grey600, other.grey600, t)!,
      grey700: Color.lerp(grey700, other.grey700, t)!,
      grey800: Color.lerp(grey800, other.grey800, t)!,
      grey900: Color.lerp(grey900, other.grey900, t)!,
      grey1000: Color.lerp(grey1000, other.grey1000, t)!,
      strokeBase: Color.lerp(strokeBase, other.strokeBase, t)!,
      strokeAlternate: Color.lerp(strokeAlternate, other.strokeAlternate, t)!,
      strokeDisable: Color.lerp(strokeDisable, other.strokeDisable, t)!,
      strokePrimary: Color.lerp(strokePrimary, other.strokePrimary, t)!,
      errorBase: Color.lerp(errorBase, other.errorBase, t)!,
      errorDark: Color.lerp(errorDark, other.errorDark, t)!,
      errorAlternate: Color.lerp(errorAlternate, other.errorAlternate, t)!,
      errorDisable: Color.lerp(errorDisable, other.errorDisable, t)!,
      successBase: Color.lerp(successBase, other.successBase, t)!,
      successDark: Color.lerp(successDark, other.successDark, t)!,
      successAlternate: Color.lerp(successAlternate, other.successAlternate, t)!,
      successDisable: Color.lerp(successDisable, other.successDisable, t)!,
      warningBase: Color.lerp(warningBase, other.warningBase, t)!,
      warningDark: Color.lerp(warningDark, other.warningDark, t)!,
      warningAlternate: Color.lerp(warningAlternate, other.warningAlternate, t)!,
      warningDisable: Color.lerp(warningDisable, other.warningDisable, t)!,
      background: Color.lerp(background, other.background, t)!,
      chipBase: Color.lerp(chipBase, other.chipBase, t)!,
      chipAlternate: Color.lerp(chipAlternate, other.chipAlternate, t)!,
      chipDisable: Color.lerp(chipDisable, other.chipDisable, t)!,
    );
  }
}
