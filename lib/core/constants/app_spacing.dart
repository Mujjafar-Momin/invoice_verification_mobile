import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AppSpacing {
  AppSpacing._();

  static Widget custom({double? height, double? width}) => SizedBox(height: height, width: width);

  // Heights
  static Widget zero = const SizedBox.shrink();
  static Widget h32 = 32.h;
  static Widget h24 = 24.h;
  static Widget h16 = 16.h;
  static Widget h12 = 12.h;
  static Widget h8 = 8.h;
  static Widget h4 = 4.h;
  static Widget h2 = 2.h;

  // Widths
  static Widget w32 = 32.w;
  static Widget w24 = 24.w;
  static Widget w16 = 16.w;
  static Widget w12 = 12.w;
  static Widget w8 = 8.w;
  static Widget w4 = 4.w;
  static Widget w2 = 2.w;
}
