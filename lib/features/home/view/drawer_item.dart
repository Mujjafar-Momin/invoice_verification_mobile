import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class DrawerItem extends StatelessWidget {
  final PhosphorIconData icon;
  final String text;
  final VoidCallback? onTap;
  final Color? color;

  const DrawerItem({required this.icon, required this.text, this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.back();
        onTap?.call();
      },
      child: Row(
        children: [
          ImageView(
            imageData: ImageData(type: ImageType.icon, iconData: icon),
            height: 20,
            width: 20,
            color: color ?? AppState.appColor.textPrimary,
          ),
          AppSpacing.w12,
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppState.appTextStyle.body2Medium.copyWith(color: color ?? AppState.appColor.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
