import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AppDrawerHeader extends StatelessWidget {
  const AppDrawerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      color: AppState.appColor.primary,
      padding: EdgeInsets.fromLTRB(16.0, context.mediaQueryPadding.top + 40, 8, 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppState.appColor.surfaceLight,
                child: ImageView(
                  imageData: ImageData(type: ImageType.asset, src: AppImages.appLogo),
                  height: 40,
                  width: 140,
                  fit: BoxFit.contain,
                ),
              ),
              AppSpacing.w12,
              Expanded(
                child: Text(
                  'AllScan Invoice Verification',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppState.appTextStyle.body2SemiBold.copyWith(color: AppState.appColor.grey100),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
