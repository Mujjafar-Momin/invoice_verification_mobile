import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AppConfirmationSheet extends StatelessWidget {
  const AppConfirmationSheet({
    super.key,
    required this.title,
    required this.subTitle,
    this.onConfirm,
    this.onClose,
    required this.primaryButtonText,
    required this.secondaryButtonText,
    this.primaryButtonBackgroundColor,
    this.secondaryButtonBackgroundColor,
    this.primaryButtonTextColor,
    this.secondaryButtonTextColor,
  });

  final String title;
  final String subTitle;
  final String primaryButtonText;
  final String secondaryButtonText;
  final VoidCallback? onConfirm;
  final VoidCallback? onClose;
  final Color? primaryButtonBackgroundColor;
  final Color? secondaryButtonBackgroundColor;
  final Color? primaryButtonTextColor;
  final Color? secondaryButtonTextColor;

  @override
  Widget build(BuildContext context) {
    return AppExpandedBottomSheetWrapper(
      showClose: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSpacing.h16,
          Text(title, style: AppState.appTextStyle.heading4),
          AppSpacing.h16,
          Divider(color: AppState.appColor.strokeBase),
          AppSpacing.h16,
          Text(subTitle, style: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textSecondary)),
          AppSpacing.h32,
          SizedBox(
            height: 50,
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    borderColor: primaryButtonBackgroundColor ?? AppState.appColor.errorAlternate,
                    backgroundColor: primaryButtonBackgroundColor ?? AppState.appColor.errorAlternate,
                    textColor: primaryButtonTextColor ?? AppState.appColor.errorDark,
                    title: primaryButtonText,
                    onPressed: () async {
                      Get.back();
                      onConfirm?.call();
                    },
                  ),
                ),
                AppSpacing.w16,
                Expanded(
                  child: AppButton(
                    borderColor: secondaryButtonBackgroundColor ?? AppState.appColor.buttonTertiaryBase,
                    backgroundColor: secondaryButtonBackgroundColor ?? AppState.appColor.buttonTertiaryBase,
                    textColor: secondaryButtonTextColor ?? AppState.appColor.textSecondary,
                    title: secondaryButtonText,
                    onPressed: () {
                      Get.back();
                      onClose?.call();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
