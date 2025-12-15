import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class HomeController extends GetxController {
  /// Booleans
  final isLoading = false.obs;
  final repository = HomeService();
  PackageInfo? packageInfo;

  /// Lifecycle
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    fetchUserSettings();
    getAppInfo();
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// fetchUserSettings() --> Fetches user settings from the repository and stores them in local storage.
  Future<void> fetchUserSettings() async {
    try {
      checkHealth();
      AppState.flowType = FlowType.idle;
      isLoading(true);
      update();
      await repository.getUserSettings();
    } catch (e, s) {
      AppLogger.print('fetchUserSettings-->$e $s');
    } finally {
      isLoading(false);
      update();
    }
  }

  /// checkHealth() -> Checks the health status of the API.
  Future<bool> checkHealth() async {
    try {
      isLoading(true);
      update();
      final isHealthy = await AuthService().checkHealth();
      return isHealthy;
    } catch (e, s) {
      AppLogger.print('checkHealth-->$e $s');
      return false;
    } finally {
      isLoading(false);
      update();
    }
  }

  Future<void> getAppInfo() async {
    packageInfo = await PackageInfo.fromPlatform();
    AppState.version = packageInfo?.version ?? '1.0.0';
    AppState.buildNumber = packageInfo?.buildNumber ?? '1';
  }

  /// navigatePickerFlow() --> Navigates to the appropriate screen based on user settings.
  void navigatePickerFlow() {
    if (AppStorage.userSetting?.rackEnabled ?? false) {
      AppRoutingUtils.toRackListingScreen()?.then((value) => fetchUserSettings());
    } else {
      AppRoutingUtils.toInvoiceListScreen()?.then((value) => fetchUserSettings());
    }
  }
}
