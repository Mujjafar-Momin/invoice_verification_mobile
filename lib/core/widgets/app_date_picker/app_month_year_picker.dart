import 'package:flutter/cupertino.dart';
import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AppMonthYearPicker extends StatefulWidget {
  final String title;
  final Function(DateTime)? onDateSelected;
  final DateTime? initialDateTime;
  final DateTime? maximumDate;
  final DateTime? minimumDate;

  const AppMonthYearPicker({
    super.key,
    required this.title,
    this.onDateSelected,
    this.initialDateTime,
    this.maximumDate,
    this.minimumDate,
  });

  @override
  State<AppMonthYearPicker> createState() => _AppMonthYearPickerState();

  static void showSheet({
    required String title,
    DateTime? initialDateTime,
    DateTime? maximumDate,
    DateTime? minimumDate,
    Function(DateTime)? onDateSelected,
  }) {
    AppBottomSheet.closeSheet(
      height: AppState.screenHeight * .5,
      child: AppMonthYearPicker(
        title: title,
        initialDateTime: initialDateTime,
        maximumDate: maximumDate,
        minimumDate: minimumDate,
        onDateSelected: onDateSelected,
      ),
    );
  }
}

class _AppMonthYearPickerState extends State<AppMonthYearPicker> {
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(widget.title, style: AppState.appTextStyle.heading4),
        AppSpacing.h16,
        const AppHorizontalDivider(thickness: 1, height: 1),
        AppSpacing.h12,
        Flexible(
          child: CupertinoDatePicker(
            initialDateTime: widget.initialDateTime ?? DateTime.now(),
            mode: CupertinoDatePickerMode.monthYear,
            onDateTimeChanged: (DateTime newDate) {
              setState(() {
                selectedDate = newDate;
              });
            },
            maximumDate: widget.maximumDate ?? DateTime(DateTime.now().year + 5),
            minimumDate: widget.minimumDate,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: AppButton(
                title: 'Cancel',
                backgroundColor: AppState.appColor.buttonTertiaryBase,
                textColor: AppState.appColor.textPrimary,
                borderColor: AppState.appColor.buttonTertiaryBase,
                onPressed: () {
                  Get.back();
                },
              ),
            ),
            AppSpacing.w16,
            Expanded(
              child: AppButton(
                title: 'Apply',
                onPressed: () {
                  widget.onDateSelected?.call(selectedDate);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
