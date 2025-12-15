import 'dart:io';

import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class AppState {
  AppState._();

  static FlavourType appFlavour = FlavourType.dev;

  static String version = '1.0.0';
  static String buildNumber = '1';

  static bool get isWeb => kIsWeb;

  static bool get isIos => Platform.isIOS;

  static bool get isAndroid => Platform.isAndroid;

  static bool get isFold {
    return (Get.context?.width ?? 600) > 600;
  }

  static String privacyPolicyUrl = '';

  static FlowType flowType = FlowType.idle;

  static bool get isPickerFlow {
    return flowType == FlowType.picker;
  }

  static bool get isLogin {
    return AppStorage.isLogin &&
        AppStorage.qrData != null &&
        (AppStorage.qrData?.baseUrl ?? '').isNotEmpty &&
        (AppStorage.userDetails?.accessToken ?? '').isNotEmpty;
  }

  static double get screenWidth {
    return Get.context?.width ?? 0;
  }

  static double get bottomPadding {
    return Get.context != null ? MediaQuery.of(Get.context!).viewPadding.bottom : 0;
  }

  static double get screenHeight {
    return Get.context?.height ?? 0;
  }

  static final appColor = Theme.of(Get.context!).extension<AppCustomColors>()!;

  static final appTextStyle = Theme.of(Get.context!).extension<AppCustomTextTheme>()!;

  static void initState({String baseUrl = '', String token = '', String refreshToken = ''}) {
    ApiNetwork.initialize(
      baseUrl: baseUrl,
      token: token,
      refreshToken: refreshToken,
      enableLogs: true,
      onError: (message) {
        AppToast.show(message: message, type: ToastType.error);
      },
      onRefresh: () async {
        return await AuthService().refreshToken();
      },
    );
  }

  /// requestCameraPermission() -> Requests camera permission from the user.
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) return true;

    if (status.isDenied) {
      final result = await Permission.camera.request();
      return result.isGranted;
    }

    if (status.isPermanentlyDenied) {
      return false;
    }

    return false;
  }
}
