import 'package:flutter/services.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.title,
    this.hintTextStyle,
    this.keyboardType,
    this.titleColor,
    this.maxLines,
    this.autofillHints,
    this.isMandatory = false,
    this.obscureText = false,
    this.subtitle = '',
    this.onChange,
    this.readOnly,
    this.prefix,
    this.suffix,
    this.padding,
    this.contentPadding,
    this.onTap,
    this.inputFormatters,
    this.validator,
    this.spacing,
    this.onEditingComplete,
    this.onTapUpOutside,
    this.onFieldSubmitted,
    this.onTapOutside,
    this.textInputAction,
    this.focusNode,
  });

  final String hintText;
  final String title;
  final int? maxLines;
  final TextStyle? hintTextStyle;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<String>? autofillHints;
  final bool isMandatory;
  final bool? readOnly;
  final bool obscureText;
  final Widget? prefix;
  final Color? titleColor;
  final Widget? suffix;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? contentPadding;
  final void Function()? onTap;
  final void Function(String value)? onChange;
  final String subtitle;
  final Widget? spacing;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onEditingComplete;
  final TapRegionCallback? onTapOutside;
  final TapRegionUpCallback? onTapUpOutside;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppState.appColor.strokeAlternate, width: 1),
    );

    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.trim().isNotEmpty) ...[MandatoryText(isMandatory: isMandatory, title: title), AppSpacing.h8],
          TextFormField(
            controller: controller,
            validator: validator,
            onChanged: onChange,
            focusNode: focusNode,
            onTap: onTap,
            obscureText: obscureText,
            cursorColor: AppState.appColor.primary,
            keyboardType: keyboardType ?? TextInputType.text,
            readOnly: readOnly ?? false,
            maxLines: maxLines ?? 1,
            onEditingComplete: onEditingComplete,
            onTapOutside: onTapOutside,
            onFieldSubmitted: onFieldSubmitted,
            onTapUpOutside: onTapUpOutside,
            style: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textPrimary),
            autocorrect: true,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters ?? [NoLeadingSpaceFormatter()],
            autofillHints: autofillHints ?? const ['username'],
            decoration: InputDecoration(
              hintText: hintText,
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: AppState.appColor.strokeAlternate, width: 2),
              ),
              errorBorder: border.copyWith(borderSide: BorderSide(color: AppState.appColor.errorBase)),
              focusedErrorBorder: border.copyWith(borderSide: BorderSide(color: AppState.appColor.errorBase)),
              prefixIcon: prefix,
              suffixIcon: suffix,
              contentPadding: contentPadding ?? const EdgeInsets.all(16),
              hintStyle:
                  hintTextStyle ?? AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textTertiary),
              isDense: true,
              filled: true,
              fillColor: readOnly == true ? AppState.appColor.grey100 : AppState.appColor.transparent,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            AppSpacing.h8,
            Text(
              ' $subtitle',
              style: AppState.appTextStyle.captionRegular.copyWith(color: AppState.appColor.textTertiary),
            ),
          ],
          if (spacing != null) spacing! else AppSpacing.h16,
        ],
      ),
    );
  }
}
