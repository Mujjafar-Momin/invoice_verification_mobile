import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class ManualTrayScanBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ManualTrayScanController>(() => ManualTrayScanController());
  }
}
