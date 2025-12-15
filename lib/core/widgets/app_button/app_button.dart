import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    this.title,
    this.backgroundColor,
    this.borderColor,
    this.onPressed,
    this.onDisabled,
    this.textColor,
    this.padding,
    this.fontSize,
    this.borderRadius,
    this.height,
    this.isLoading = false,
    this.isDisabled = false,
  });

  final String? title;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final void Function()? onPressed;
  final void Function()? onDisabled;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;
  final bool isDisabled;
  final double? fontSize;
  final double? height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: isDisabled ? AppState.appColor.buttonDisable : (backgroundColor ?? AppState.appColor.primary),
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
        border: Border.all(
          color: isDisabled ? AppState.appColor.buttonDisable : (borderColor ?? AppState.appColor.primary),
        ),
      ),
      child: Material(
        color: isDisabled ? AppState.appColor.buttonDisable : (backgroundColor ?? AppState.appColor.primary),
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
        child: InkWell(
          onTap: () {
            if (isLoading || isDisabled) {
              onDisabled?.call();
              return;
            }
            onPressed?.call();
          },
          highlightColor: AppState.appColor.primary.withValues(alpha: 0.1),
          splashColor: AppState.appColor.primarySurface1.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(borderRadius ?? 12),
          child: Padding(
            padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      title ?? 'Submit',
                      style: AppState.appTextStyle.body2Medium.copyWith(
                        fontSize: fontSize,
                        color: textColor ?? AppState.appColor.surfaceLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isLoading) ...[
                    AppSpacing.w8,
                    SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(textColor ?? AppState.appColor.surfaceLight),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
