import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:flutter/services.dart';

class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    this.onCancel,
    this.onChanged,
    this.hintText,
    this.inputFormatters,
    this.onTap,
  });

  final TextEditingController controller;
  final String? hintText;
  final void Function()? onCancel;
  final void Function(String)? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final void Function()? onTap;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      style: AppState.appTextStyle.body3Regular.copyWith(decoration: TextDecoration.none),
      onChanged: (value) {
        setState(() {});
        widget.onChanged?.call(value);
      },
      onTap: widget.onTap,
      controller: widget.controller,
      inputFormatters: widget.inputFormatters,
      decoration: InputDecoration(
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: ImageView(
            imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsLight.magnifyingGlass),
            color: AppState.appColor.iconSecondary,
            height: 20,
          ),
        ),
        suffixIcon: widget.controller.text.trim().isEmpty
            ? null
            : GestureDetector(
                onTap: () {
                  widget.onCancel?.call();
                  widget.controller.clear();
                  setState(() {});
                },
                child: ImageView(
                  imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsLight.x),
                  color: AppState.appColor.iconSecondary,
                  height: 18,
                ),
              ),
        isDense: true,
        hintText: widget.hintText ?? 'Search',
        hintStyle: AppState.appTextStyle.body2Regular.copyWith(color: AppState.appColor.textTertiary),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppState.appColor.strokeBase),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppState.appColor.strokeBase),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppState.appColor.strokeBase),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppState.appColor.strokeBase),
        ),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
