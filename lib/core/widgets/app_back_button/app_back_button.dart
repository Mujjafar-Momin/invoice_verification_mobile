import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onTap, this.iconData, this.padding});

  final VoidCallback? onTap;
  final PhosphorIconData? iconData;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.only(left: 16),
      child: InkWell(
        onTap: () {
          if (onTap == null) {
            Get.back();
          } else {
            onTap?.call();
          }
        },
        child: ImageView(
          imageData: ImageData(type: ImageType.icon, iconData: iconData ?? PhosphorIconsBold.caretLeft),
          color: AppState.appColor.grey100,
          height: 24,
          width: 24,
        ),
      ),
    );
  }
}
