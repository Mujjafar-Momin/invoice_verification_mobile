import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class OnboardingController extends GetxController {
  final PageController controller = PageController();
  int currentPage = 0;

  /// Sample data using MasterModel
  final List<ReqMasterModel> onboardingData = [
    ReqMasterModel(
      path: AppImages.onboard_1,
      name: "Connect Easily",
      value: "Just scan the code provided to quickly connect your app.",
    ),
    ReqMasterModel(
      path: AppImages.onboard_2,
      name: "Sign In",
      value: "Log in securely with your username and password.",
    ),
    ReqMasterModel(path: AppImages.onboard_3, name: "Ready to Go", value: "Start using the app without any hassle!"),
  ];

  /// Navigate to the next page or to the LanServerSyncScreen if it's the last page
  Future<void> nextPage() async {
    if (currentPage < onboardingData.length - 1) {
      controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
    } else {
      Get.to(() => const LanServerSyncScreen(), binding: AuthBinding(), transition: Transition.downToUp);
    }
  }
}
