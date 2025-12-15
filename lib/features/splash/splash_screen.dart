import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (AppState.isLogin) {
        AppState.initState(
          baseUrl: AppStorage.qrData?.baseUrl ?? '',
          refreshToken: AppStorage.userDetails?.refreshToken ?? '',
          token: AppStorage.userDetails?.accessToken ?? '',
        );
        AppRoutingUtils.offAllHome();
      } else {
        AppRoutingUtils.offAllOnboarding();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: AppLogo()));
  }
}
