import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class PrioritySheet extends StatefulWidget {
  final InvoiceController controller;

  const PrioritySheet({super.key, required this.controller});

  static void show(InvoiceController controller) {
    AppBottomSheet.closeSheet(
      height: AppState.screenHeight * .4,
      child: PrioritySheet(controller: controller),
    );
  }

  @override
  State<PrioritySheet> createState() => _PrioritySheetState();
}

class _PrioritySheetState extends State<PrioritySheet> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: RadioGroup<InvoicePriority>(
            groupValue: widget.controller.selectedPriority,
            onChanged: (value) {
              if (value != null) {
                widget.controller.setPriorityFilter(value);
                setState(() {});
              }
            },
            child: Column(
              children: <Widget>[
                RadioListTile<InvoicePriority>(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppState.appColor.primary,
                  title: Text('Low', style: AppState.appTextStyle.body1Medium),
                  value: InvoicePriority.low,
                ),
                RadioListTile<InvoicePriority>(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppState.appColor.primary,
                  title: Text('Medium', style: AppState.appTextStyle.body1Medium),
                  value: InvoicePriority.medium,
                ),
                RadioListTile<InvoicePriority>(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppState.appColor.primary,
                  title: Text('High', style: AppState.appTextStyle.body1Medium),
                  value: InvoicePriority.high,
                ),
              ],
            ),
          ),
        ),
        AppSpacing.h12,
        SizedBox(
          height: 48,
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  onPressed: () {
                    widget.controller.resetPriority();
                    Get.back();
                  },
                  borderColor: AppState.appColor.buttonAlternateDisable2,
                  backgroundColor: AppState.appColor.buttonAlternateDisable2,
                  textColor: AppState.appColor.textPrimary,
                  title: "Reset",
                ),
              ),
              AppSpacing.w12,
              Expanded(
                child: AppButton(
                  onPressed: () {
                    widget.controller.applyPriorityFilter();
                    Get.back();
                  },
                  title: "Apply",
                ),
              ),
            ],
          ),
        ),
        AppSpacing.h12,
      ],
    );
  }
}
