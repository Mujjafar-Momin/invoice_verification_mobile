import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height, this.width, this.logo});

  final double? height;
  final double? width;
  final String? logo;

  @override
  Widget build(BuildContext context) {
    return ImageView(
      height: height ?? AppState.screenWidth * .5,
      width: width ?? AppState.screenWidth * .5,
      imageData: ImageData(type: ImageType.asset, src: logo ?? AppImages.appLogo),
    );
  }
}
