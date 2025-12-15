import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class AuthController extends GetxController {
  /// Controllers
  final userNameController = TextEditingController();
  final passwordController = TextEditingController();
  QRViewController? controller;

  /// Variables
  Barcode? result;
  ResQrData? resQrData;
  String baseUrl = '';
  final repository = AuthService();

  /// Booleans
  final isLoading = false.obs;
  final isEyeClosed = true.obs;
  final agreeTerms = false.obs;
  final isSameNetwork = false.obs;

  /// Keys
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  final formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    if (kDebugMode) {
      userNameController.text = 'DHIRAJ';
      passwordController.text = '123456';
      agreeTerms.value = true;
    }
  }

  /// Login()-> Authenticates a user with the provided username and password.
  Future<void> login() async {
    final isValid = formKey.currentState?.validate() ?? false;
    if (isValid && agreeTerms.isFalse) {
      AppToast.show(message: 'Please agree terms and policy', type: ToastType.error);
      return;
    }
    if (!isValid) return;
    try {
      isLoading(true);
      update();
      final response = await repository.login(
        username: userNameController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (response != null) {
        final raw = result?.code ?? '{}';
        final decoded = jsonDecode(raw.replaceAll("'", '"'));
        final data = ResQrData.fromJson(decoded);
        AppStorage.setLogin(jsonEncode(response.toJson()), jsonEncode(data.toJson()));
        AppState.initState(
          token: response.accessToken ?? '',
          refreshToken: response.refreshToken ?? '',
          baseUrl: baseUrl,
        );
        Get.offAll(() => const HomeScreen(), binding: HomeBinding());
      }
    } catch (e, s) {
      AppLogger.print('login-->$e $s');
    } finally {
      isLoading(false);
      update();
    }
  }

  /// onQRViewCreated() -> Handles the QR code scanning and processes the scanned data.
  void onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (result != null) return;
      AppToast.show(message: 'QR scanned successfully. Please continue.', type: ToastType.success, duration: 900);
      result = scanData;
      final raw = result?.code ?? '{}';
      final decoded = jsonDecode(raw.replaceAll("'", '"'));
      resQrData = ResQrData.fromJson(decoded);
      update();
      AppLogger.print('result-->${result?.code}');
    });
  }

  /// continueScan() -> Continues the login process after a successful QR code scan.
  Future<void> continueScan() async {
    if (result == null) {
      AppToast.show(message: 'Please scan the QR', type: ToastType.error);
      return;
    }

    final raw = result?.code ?? '{}';
    final decoded = jsonDecode(raw.replaceAll("'", '"'));
    final response = ResQrData.fromJson(decoded);
    baseUrl = response.baseUrl;
    AppState.initState(baseUrl: baseUrl);

    AppLogger.print('baseUrl-->$baseUrl');

    /// Check if device is on the same network as the server
    isSameNetwork.value = false;
    final info = NetworkInfo();
    final deviceIP = await info.getWifiIP();
    final subnetMask = await info.getWifiSubmask();
    if (deviceIP != null && subnetMask != null) {
      isSameNetwork.value = checkSameNetwork(deviceIP, response.ipAddress ?? '', subnetMask);

      AppLogger.print('isSameNetwork-->${isSameNetwork.value}');

      if (isSameNetwork.isFalse) {
        AppToast.show(message: 'You are not connected to the same network as the server.', type: ToastType.error);
      }
    }

    final isServerUp = await checkHealth();

    if (isServerUp) {
      Get.to(() => const LoginScreen());
    } else {
      AppToast.show(message: 'Server is down. Please try again later.', type: ToastType.error);
    }
  }

  /// checkHealth() -> Checks the health status of the API.
  Future<bool> checkHealth() async {
    try {
      isLoading(true);
      update();
      final isHealthy = await repository.checkHealth();
      return isHealthy;
    } catch (e, s) {
      AppLogger.print('checkHealth-->$e $s');
      return false;
    } finally {
      isLoading(false);
      update();
    }
  }

  bool checkSameNetwork(String deviceIP, String serverIP, String subnetMask) {
    List<int> d = deviceIP.split('.').map(int.parse).toList();
    List<int> s = serverIP.split('.').map(int.parse).toList();
    List<int> m = subnetMask.split('.').map(int.parse).toList();

    for (int i = 0; i < 4; i++) {
      if ((d[i] & m[i]) != (s[i] & m[i])) return false;
    }
    return true;
  }
}
