import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class AppRoutingUtils {
  static void offAllHome() {
    Get.offAll(() => const HomeScreen(), binding: HomeBinding(), transition: Transition.cupertino);
  }

  static void offAllOnboarding() {
    Get.offAll(() => const OnboardingScreen(), binding: OnboardingBinding(), transition: Transition.cupertino);
  }

  static Future? toSelectCheckerMethodScreen() {
    return Get.to(() => const SelectCheckerMethodScreen());
  }

  static void toSelectPickerMethodScreen(ResRackMaster resRackMaster) {
    Get.to(() => SelectPickerMethodScreen(resRackMaster: resRackMaster));
  }

  static Future? toInvoiceListScreen({JsonPayLoad? arguments}) {
    return Get.to(() => const InvoiceListScreen(), binding: InvoiceBinding(), arguments: arguments);
  }

  static Future? toInvoiceDetailsScreen(JsonPayLoad arguments) {
    return Get.to(() => const InvoiceDetailsScreen(), binding: InvoiceDetailsBinding(), arguments: arguments);
  }

  static void toProductMatchScreen() {
    Get.to(() => const ProductMatchScreen());
  }

  static void toFuzzyResultScreen() {
    Get.to(() => const FuzzyResultScreen());
  }

  static Future? toRackListingScreen() {
    return Get.to(() => const RackListingScreen(), binding: RackingBinding());
  }

  static void toManualTrayScanScreen({ResRackMaster? resRackMaster, bool isNewTray = false, String invoiceId = ''}) {
    JsonPayLoad arguments = {
      'rack_data': resRackMaster,
      "tray_data": {"is_new_tray": isNewTray, "invoice_id": invoiceId},
    };
    Get.to(() => const ManualTrayScanScreen(), binding: ManualTrayScanBinding(), arguments: arguments);
  }
}
