import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class ProductUomSheet extends StatefulWidget {
  const ProductUomSheet({super.key});

  @override
  State<ProductUomSheet> createState() => _ProductUomSheetState();

  static Future show() {
    return Get.bottomSheet(
      isScrollControlled: true,
      AppBottomSheetWrapper(
        height: AppState.screenHeight * .48,
        padding: const EdgeInsets.all(8),
        showClose: true,
        child: const ProductUomSheet(),
      ),
    );
  }
}

class _ProductUomSheetState extends State<ProductUomSheet> {
  final boxUom = TextEditingController();
  final shipperUom = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Product UOM Values', style: AppState.appTextStyle.heading4),
        AppSpacing.h24,
        AppTextField(
          controller: boxUom,
          hintText: 'Enter product quantity per box',
          title: 'Box UOM',
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
        ),
        AppTextField(
          controller: shipperUom,
          hintText: 'Enter product quantity per shipper',
          title: 'Shipper UOM',
          keyboardType: TextInputType.number,
        ),
        AppSpacing.h24,
        AppButton(
          title: 'Save',
          height: 48,
          onPressed: () {
            final boxUomValue = int.tryParse(boxUom.text) ?? 0;
            final shipperUomValue = int.tryParse(shipperUom.text) ?? 0;
            if (boxUomValue <= 0 && shipperUomValue <= 0) {
              AppToast.show(message: 'Enter valid UOM values', type: ToastType.error);
              return;
            }
            Get.back(result: {'box_uom': boxUomValue, 'shipper_uom': shipperUomValue});
          },
        ),
      ],
    );
  }
}
