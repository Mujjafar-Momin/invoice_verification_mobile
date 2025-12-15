import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class VerticalGreyLine extends StatelessWidget {
  final double? height;
  final Color? color;

  const VerticalGreyLine({super.key, this.height, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: height ?? double.maxFinite, color: color ?? AppState.appColor.background);
  }
}
