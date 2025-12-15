import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class SelectCheckerMethodScreen extends StatelessWidget {
  const SelectCheckerMethodScreen({super.key});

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
                  AppRoutingUtils.toInvoiceListScreen();
                },
                title: 'Select Invoice',
                fontSize: 30,
                borderRadius: 30,
              ),
            ),
            AppSpacing.custom(height: AppState.screenHeight * .05),
            Expanded(
              child: AppButton(
                onPressed: () {
                  AppRoutingUtils.toManualTrayScanScreen();
                },
                title: 'Scan Tray QR',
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
