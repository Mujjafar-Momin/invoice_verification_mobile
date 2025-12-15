import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

/// AppHorizontalDivider - A custom horizontal divider widget with configurable height and thickness.
class AppHorizontalDivider extends StatelessWidget {
  const AppHorizontalDivider({super.key, this.height = 8, this.thickness = 8, this.color});

  final double height;
  final double thickness;

  /// Optional divider color (default: [AppState.appColor.background])
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Divider(color: color ?? AppState.appColor.background, height: height, thickness: thickness);
  }
}
