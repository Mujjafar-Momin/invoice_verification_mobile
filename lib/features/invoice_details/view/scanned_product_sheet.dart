import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class ScannedProductSheet extends StatefulWidget {
  final ReqScannedResult scannedResult;
  final ResInvoiceProduct product;

  const ScannedProductSheet({super.key, required this.scannedResult, required this.product});

  @override
  State<ScannedProductSheet> createState() => _ScannedProductSheetState();

  static void showSheet({required ReqScannedResult scannedResult, required ResInvoiceProduct product}) {
    AppBottomSheet.closeSheet(
      child: ScannedProductSheet(scannedResult: scannedResult, product: product),
    );
  }
}

class _ScannedProductSheetState extends State<ScannedProductSheet> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(
        children: [
          ImageView(
            imageData: ImageData(type: ImageType.file, src: widget.scannedResult.imagePath ?? ""),
          ),
          AppSpacing.h16,
          Text('Batch Number: ${widget.product.batchNumber}', style: AppState.appTextStyle.body2Medium),
          AppSpacing.h16,
          Text('Expiry Date Number: ${widget.scannedResult.expiryDate}', style: AppState.appTextStyle.body2Medium),
        ],
      ),
    );
  }
}
