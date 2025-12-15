import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

/// AppToast - Used to show toast messages
class AppToast {
  AppToast._();

  static void show({
    required String message,
    required ToastType type,
    int duration = 2000,
    Widget? action,
    bool isTop = false,
  }) {
    Get.closeAllSnackbars();
    Get.showSnackbar(
      GetSnackBar(
        titleText: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppToastType(type).icons,
            AppSpacing.w12,
            Flexible(
              child: Text(
                message,
                style: AppState.appTextStyle.body2Medium.copyWith(color: AppToastType(type).color),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (action != null) ...[AppSpacing.w12, action],
          ],
        ),
        maxWidth: AppState.isFold ? AppState.screenWidth / 2 : AppState.screenWidth,
        snackPosition: isTop ? SnackPosition.TOP : SnackPosition.BOTTOM,
        messageText: AppSpacing.zero,
        backgroundColor: AppToastType(type).bgColor,
        borderRadius: 8,
        padding: const EdgeInsets.only(top: 12, bottom: 8, left: 16, right: 16),
        borderColor: AppToastType(type).color,
        margin: const EdgeInsets.all(16),
        duration: Duration(milliseconds: duration),
        isDismissible: true,
        dismissDirection: DismissDirection.horizontal,
        forwardAnimationCurve: Curves.easeOutBack,
      ),
    );
  }
}

/// Class to define toast type
class AppToastType {
  AppToastType(this.type);

  ToastType type;

  PhosphorIconData get icon {
    switch (type) {
      case ToastType.general:
        return PhosphorIconsFill.checkCircle;
      case ToastType.warning:
        return PhosphorIconsFill.checkCircle;
      case ToastType.error:
        return PhosphorIconsFill.checkCircle;
      case ToastType.success:
        return PhosphorIconsFill.checkCircle;
    }
  }

  Color get color {
    switch (type) {
      case ToastType.general:
        return AppState.appColor.textSecondary;
      case ToastType.warning:
        return AppState.appColor.warningDark;
      case ToastType.error:
        return AppState.appColor.errorDark;
      case ToastType.success:
        return AppState.appColor.successDark;
    }
  }

  Color get bgColor {
    switch (type) {
      case ToastType.general:
        return AppState.appColor.surfaceLight;
      case ToastType.warning:
        return AppState.appColor.warningAlternate;
      case ToastType.error:
        return AppState.appColor.errorAlternate;
      case ToastType.success:
        return AppState.appColor.successAlternate;
    }
  }

  Widget get icons {
    return ImageView(
      imageData: ImageData(type: ImageType.icon, iconData: icon),
      height: 24,
      width: 24,
      color: color,
    );
  }
}
