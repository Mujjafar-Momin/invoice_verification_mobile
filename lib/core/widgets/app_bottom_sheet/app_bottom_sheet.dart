import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

/// A utility class that provides a standardized way to show bottom sheets throughout the app.
/// This class helps maintain consistency in bottom sheet appearance and behavior.
class AppBottomSheet {
  /// Shows a modal bottom sheet with standardized styling and behavior along with a close button.
  ///
  /// Wraps the provided [child] widget inside an [AppBottomSheetWrapper] to apply
  /// padding, height, and optional close button at the top.
  ///
  /// - [child]: The main content to display inside the bottom sheet (required).
  /// - [isDismissible]: Allows dismissal by tapping outside the sheet (default: true).
  /// - [enableDrag]: Allows the sheet to be dragged to dismiss (default: true).
  /// - [showClose]: Whether to show a close (X) button at the top (default: true).
  /// - [backgroundColor]: Optional background color for the sheet.
  /// - [elevation]: Optional elevation (shadow) of the bottom sheet.
  /// - [padding]: Custom padding inside the bottom sheet content.
  /// - [height]: Fixed height for the bottom sheet if needed.
  ///
  /// Returns a [Future<T?>] that completes when the bottom sheet is dismissed.
  static Future<T?> closeSheet<T>({
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
    bool showClose = true,
    Color? backgroundColor,
    double? elevation,
    EdgeInsets? padding,
    double? height,
  }) {
    return Get.bottomSheet(
      isScrollControlled: true,
      AppBottomSheetWrapper(height: height, padding: padding, showClose: showClose, child: child),
      enableDrag: enableDrag,
      isDismissible: isDismissible,
    );
  }

  static void showConfirmationSheet({
    required String title,
    required String subTitle,
    required String primaryButtonText,
    required String secondaryButtonText,
    VoidCallback? onConfirm,
    VoidCallback? onClose,
    Color? primaryButtonBackgroundColor,
    Color? secondaryButtonBackgroundColor,
    Color? primaryButtonTextColor,
    Color? secondaryButtonTextColor,
  }) {
    Get.bottomSheet(
      AppConfirmationSheet(
        title: title,
        subTitle: subTitle,
        primaryButtonText: primaryButtonText,
        secondaryButtonText: secondaryButtonText,
        onConfirm: onConfirm,
        onClose: onClose,
        primaryButtonBackgroundColor: primaryButtonBackgroundColor,
        secondaryButtonBackgroundColor: secondaryButtonBackgroundColor,
        primaryButtonTextColor: primaryButtonTextColor,
        secondaryButtonTextColor: secondaryButtonTextColor,
      ),
      isScrollControlled: false,
      enableDrag: false,
      backgroundColor: AppState.appColor.transparent,
      barrierColor: AppState.appColor.textPrimary.withValues(alpha: .45),
      isDismissible: false,
    );
  }
}
