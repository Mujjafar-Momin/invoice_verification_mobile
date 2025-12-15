import 'package:flutter/material.dart';

@immutable
class AppCustomTextTheme extends ThemeExtension<AppCustomTextTheme> {
  const AppCustomTextTheme({
    required this.heading1,
    required this.heading2,
    required this.heading3,
    required this.heading4,
    required this.body1SemiBold,
    required this.body1Medium,
    required this.body1Regular,
    required this.body2SemiBold,
    required this.body2Medium,
    required this.body2Regular,
    required this.body3SemiBold,
    required this.body3Medium,
    required this.body3Regular,
    required this.captionSemiBold,
    required this.captionMedium,
    required this.captionRegular,
  });

  final TextStyle heading1;
  final TextStyle heading2;
  final TextStyle heading3;
  final TextStyle heading4;
  final TextStyle body1SemiBold;
  final TextStyle body1Medium;
  final TextStyle body1Regular;
  final TextStyle body2SemiBold;
  final TextStyle body2Medium;
  final TextStyle body2Regular;
  final TextStyle body3SemiBold;
  final TextStyle body3Medium;
  final TextStyle body3Regular;
  final TextStyle captionSemiBold;
  final TextStyle captionMedium;
  final TextStyle captionRegular;

  @override
  AppCustomTextTheme copyWith({
    TextStyle? heading1,
    TextStyle? heading2,
    TextStyle? heading3,
    TextStyle? heading4,
    TextStyle? body1SemiBold,
    TextStyle? body1Medium,
    TextStyle? body1Regular,
    TextStyle? body2SemiBold,
    TextStyle? body2Medium,
    TextStyle? body2Regular,
    TextStyle? body3SemiBold,
    TextStyle? body3Medium,
    TextStyle? body3Regular,
    TextStyle? captionSemiBold,
    TextStyle? captionMedium,
    TextStyle? captionRegular,
  }) {
    return AppCustomTextTheme(
      heading1: heading1 ?? this.heading1,
      heading2: heading2 ?? this.heading2,
      heading3: heading3 ?? this.heading3,
      heading4: heading4 ?? this.heading4,
      body1SemiBold: body1SemiBold ?? this.body1SemiBold,
      body1Medium: body1Medium ?? this.body1Medium,
      body1Regular: body1Regular ?? this.body1Regular,
      body2SemiBold: body2SemiBold ?? this.body2SemiBold,
      body2Medium: body2Medium ?? this.body2Medium,
      body2Regular: body2Regular ?? this.body2Regular,
      body3SemiBold: body3SemiBold ?? this.body3SemiBold,
      body3Medium: body3Medium ?? this.body3Medium,
      body3Regular: body3Regular ?? this.body3Regular,
      captionSemiBold: captionSemiBold ?? this.captionSemiBold,
      captionMedium: captionMedium ?? this.captionMedium,
      captionRegular: captionRegular ?? this.captionRegular,
    );
  }

  @override
  AppCustomTextTheme lerp(ThemeExtension<AppCustomTextTheme>? other, double t) {
    if (other is! AppCustomTextTheme) return this;
    return AppCustomTextTheme(
      heading1: TextStyle.lerp(heading1, other.heading1, t)!,
      heading2: TextStyle.lerp(heading2, other.heading2, t)!,
      heading3: TextStyle.lerp(heading3, other.heading3, t)!,
      heading4: TextStyle.lerp(heading4, other.heading4, t)!,
      body1SemiBold: TextStyle.lerp(body1SemiBold, other.body1SemiBold, t)!,
      body1Medium: TextStyle.lerp(body1Medium, other.body1Medium, t)!,
      body1Regular: TextStyle.lerp(body1Regular, other.body1Regular, t)!,
      body2SemiBold: TextStyle.lerp(body2SemiBold, other.body2SemiBold, t)!,
      body2Medium: TextStyle.lerp(body2Medium, other.body2Medium, t)!,
      body2Regular: TextStyle.lerp(body2Regular, other.body2Regular, t)!,
      body3SemiBold: TextStyle.lerp(body3SemiBold, other.body3SemiBold, t)!,
      body3Medium: TextStyle.lerp(body3Medium, other.body3Medium, t)!,
      body3Regular: TextStyle.lerp(body3Regular, other.body3Regular, t)!,
      captionSemiBold: TextStyle.lerp(captionSemiBold, other.captionSemiBold, t)!,
      captionMedium: TextStyle.lerp(captionMedium, other.captionMedium, t)!,
      captionRegular: TextStyle.lerp(captionRegular, other.captionRegular, t)!,
    );
  }
}
