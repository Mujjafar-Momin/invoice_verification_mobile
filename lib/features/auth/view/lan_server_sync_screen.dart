import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class LanServerSyncScreen extends StatelessWidget {
  const LanServerSyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (controller) {
        return PopScope(
          canPop: false,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: AppState.appColor.primary,
              elevation: 0,
              centerTitle: true,
              leading: const SizedBox.shrink(),
              title: Text(
                'LAN Server Sync',
                style: AppState.appTextStyle.heading3.copyWith(color: AppState.appColor.surfaceLight),
              ),
              actions: [
                GestureDetector(
                  onTap: () {
                    controller.result = null;
                    controller.resQrData = null;
                    controller.isLoading.value = false;
                    controller.update();
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 24),
                    child: ImageView(
                      imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.arrowClockwise),
                      color: AppState.appColor.grey100,
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: controller.resQrData == null
                ? AppSpacing.zero
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (controller.resQrData != null && (controller.resQrData?.ipAddress ?? "").isNotEmpty) ...[
                          Text('IP: ${controller.resQrData?.ipAddress}', style: AppState.appTextStyle.body2Medium),
                          AppSpacing.h8,
                          Text('PORT: ${controller.resQrData?.port}', style: AppState.appTextStyle.body2Medium),
                          AppSpacing.h8,
                          Text('Baseurl: ${controller.resQrData?.baseUrl}', style: AppState.appTextStyle.body2Medium),
                          AppSpacing.h16,
                        ],
                        SizedBox(
                          height: 48,
                          child: AppButton(
                            onPressed: () {
                              controller.continueScan();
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
          ),
        );
      },
    );
  }
}
