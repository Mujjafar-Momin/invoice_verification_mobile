import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

final ThemeData lightTheme = ThemeData(
  fontFamily: FontConstants.fontFamily,
  brightness: Brightness.light,
  splashColor: AppLightColors.transparent,
  highlightColor: AppLightColors.transparent,
  colorScheme: ColorScheme.fromSeed(seedColor: AppLightColors.primary, brightness: Brightness.light),
  extensions: <ThemeExtension<dynamic>>[appCustomTextTheme, appCustomLightColors],
  appBarTheme: const AppBarTheme(backgroundColor: AppLightColors.surfaceLight, elevation: 0),
  scaffoldBackgroundColor: AppLightColors.surfaceLight,
  tabBarTheme: TabBarThemeData(
    labelColor: AppLightColors.textPrimary,
    unselectedLabelColor: AppLightColors.textSecondary,
    indicatorSize: TabBarIndicatorSize.tab,
    dividerHeight: 0,
    labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    labelStyle: AppTextStyle.body2SemiBold.copyWith(color: AppLightColors.textPrimary, overflow: TextOverflow.ellipsis),
    unselectedLabelStyle: AppTextStyle.body2Regular.copyWith(
      color: AppLightColors.textSecondary,
      overflow: TextOverflow.ellipsis,
    ),
    indicator: BoxDecoration(
      borderRadius: BorderRadius.circular(4),
      color: AppLightColors.surfaceLight,
      boxShadow: [const BoxShadow(color: AppLightColors.grey400, offset: Offset(0, 2), blurRadius: 4, spreadRadius: 1)],
    ),
  ),
);
