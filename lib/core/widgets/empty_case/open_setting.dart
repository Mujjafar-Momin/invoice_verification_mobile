import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class OpenSetting extends StatelessWidget {
  const OpenSetting({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Camera Permission Needed", textAlign: TextAlign.center, style: AppState.appTextStyle.heading4),
            AppSpacing.h4,
            Text(
              "We need access to your camera to scan the QR code and complete the LAN server synchronization.",
              textAlign: TextAlign.center,
              style: AppState.appTextStyle.body2Medium.copyWith(color: AppState.appColor.textSecondary),
            ),
            AppSpacing.h32,
            AppButton(
              title: "Open Settings",
              onPressed: () async {
                await openAppSettings();
                Future.delayed(const Duration(milliseconds: 800), () {
                  Get.back();
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
