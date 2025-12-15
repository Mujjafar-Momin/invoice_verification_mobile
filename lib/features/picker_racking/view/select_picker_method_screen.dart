import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class SelectPickerMethodScreen extends StatelessWidget {
  final ResRackMaster resRackMaster;

  const SelectPickerMethodScreen({super.key, required this.resRackMaster});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AllScanAppBar(title: 'Select Method'),
      body: Padding(
        padding: EdgeInsets.all(AppState.screenHeight * .05),
        child: Column(
          children: [
            AppSpacing.custom(height: AppState.screenHeight * .1),
            Expanded(
              child: AppButton(
                onPressed: () {
                  AppRoutingUtils.toManualTrayScanScreen(resRackMaster: resRackMaster);
                },
                title: 'Scan Tray QR',
                fontSize: 30,
                borderRadius: 30,
              ),
            ),
            AppSpacing.custom(height: AppState.screenHeight * .05),
            Expanded(
              child: AppButton(
                onPressed: () {
                  AppRoutingUtils.toInvoiceListScreen();
                },
                title: 'Pre-Pick',
                fontSize: 30,
                borderRadius: 30,
              ),
            ),
            AppSpacing.custom(height: AppState.screenHeight * .1),
          ],
        ),
      ),
    );
  }
}
