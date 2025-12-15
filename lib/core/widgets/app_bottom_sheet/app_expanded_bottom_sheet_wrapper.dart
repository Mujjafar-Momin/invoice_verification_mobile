import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

///Wrapper class for bottom sheet UI and close button
class AppExpandedBottomSheetWrapper extends StatelessWidget {
  const AppExpandedBottomSheetWrapper({
    super.key,
    required this.child,
    this.padding,
    required this.showClose,
    this.height,
    this.width,
  });

  final Widget child;
  final EdgeInsets? padding;
  final bool showClose;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: lightTheme,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showClose)
            GestureDetector(
              onTap: () => Get.back(),
              child: CircleAvatar(
                radius: 24,
                backgroundColor: AppState.appColor.iconPrimary,
                child: ImageView(
                  imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsLight.x),
                  color: AppState.appColor.surfaceLight,
                ),
              ),
            ),
          AppSpacing.h12,
          Container(
            padding: padding ?? const EdgeInsets.only(bottom: 16, left: 16, right: 16, top: 12),
            margin: const EdgeInsets.all(12) + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            decoration: BoxDecoration(
              color: AppState.appColor.surfaceLight,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(12)),
            ),
            child: GestureDetector(
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: Column(
                children: [
                  Container(height: 2, width: 60, color: AppState.appColor.strokeAlternate),
                  AppSpacing.h16,
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
