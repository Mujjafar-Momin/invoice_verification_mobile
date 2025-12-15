import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

final ThemeData darkTheme = ThemeData(
  fontFamily: FontConstants.fontFamily,
  brightness: Brightness.dark,
  splashColor: AppDarkColors.transparent,
  highlightColor: AppDarkColors.transparent,
  colorScheme: ColorScheme.fromSeed(seedColor: AppDarkColors.primary, brightness: Brightness.dark),
  extensions: <ThemeExtension<dynamic>>[appCustomTextTheme, appCustomDarkColors],
  appBarTheme: const AppBarTheme(backgroundColor: AppDarkColors.surfaceLight, elevation: 0),
  scaffoldBackgroundColor: AppDarkColors.surfaceLight,
  tabBarTheme: TabBarThemeData(
    labelColor: AppDarkColors.textPrimary,
    unselectedLabelColor: AppDarkColors.textSecondary,
    indicatorSize: TabBarIndicatorSize.tab,
    dividerHeight: 0,
    labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    labelStyle: AppTextStyle.body2SemiBold.copyWith(color: AppDarkColors.textPrimary, overflow: TextOverflow.ellipsis),
    unselectedLabelStyle: AppTextStyle.body2Regular.copyWith(
      color: AppDarkColors.textSecondary,
      overflow: TextOverflow.ellipsis,
    ),
    indicator: BoxDecoration(
      borderRadius: BorderRadius.circular(4),
      color: AppDarkColors.surfaceLight,
      boxShadow: [const BoxShadow(color: AppDarkColors.grey400, offset: Offset(0, 2), blurRadius: 4, spreadRadius: 1)],
    ),
  ),
);
