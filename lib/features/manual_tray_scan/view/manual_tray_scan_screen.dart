import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class ManualTrayScanScreen extends StatelessWidget {
  const ManualTrayScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ManualTrayScanController>(
      builder: (controller) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: const AllScanAppBar(title: 'Scan Tray'),
          bottomSheet: Container(
            height: 200,
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24) +
                EdgeInsets.only(bottom: context.mediaQuery.viewPadding.bottom),
            child: Column(
              children: [
                AppTextField(
                  controller: controller.manualTrayController,
                  hintText: 'Enter tray number',
                  title: 'Manual Tray Number',
                  onChange: (value) {
                    controller.result = null;
                    controller.update();
                  },
                ),
                if (controller.isNewTray.isTrue)
                  SizedBox(
                    height: 48,
                    child: AppButton(
                      onPressed: () {
                        controller.attachTrayWithInvoice();
                      },
                      isLoading: controller.isLoading.value,
                      title: 'Add Tray',
                      padding: EdgeInsets.zero,
                    ),
                  ),
                if (controller.isNewTray.isFalse)
                  SizedBox(
                    height: 48,
                    child: AppButton(
                      onPressed: () {
                        controller.continueManualTray();
                      },
                      isLoading: controller.isLoading.value,
                      title: 'Continue',
                      padding: EdgeInsets.zero,
                    ),
                  ),
              ],
            ),
          ),
          body: FutureBuilder(
            future: AppState.requestCameraPermission(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.data == false) {
                return const OpenSetting();
              }

              return Stack(
                children: [
                  QRView(key: controller.qrKey, onQRViewCreated: controller.onQRViewCreated),
                  Center(
                    child: ImageView(
                      imageData: ImageData(type: ImageType.asset, src: AppImages.qrBorderPng),
                      height: AppState.screenWidth - 32,
                      width: AppState.screenWidth - 32,
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
