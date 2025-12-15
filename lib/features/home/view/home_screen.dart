import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppState.appColor.primary,
            foregroundColor: AppState.appColor.grey100,
            centerTitle: true,
            title: Text('Home', style: AppState.appTextStyle.heading3.copyWith(color: AppState.appColor.grey100)),
          ),
          drawerScrimColor: AppState.appColor.textPrimary.withValues(alpha: .7),
          drawer: Drawer(
            backgroundColor: AppState.appColor.surfaceAlternate,
            shape: OutlineInputBorder(
              borderRadius: BorderRadius.horizontal(right: Radius.circular(AppState.screenWidth * .05)),
              borderSide: BorderSide.none,
            ),
            child: Column(
              children: [
                const AppDrawerHeader(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const DrawerItem(icon: PhosphorIconsRegular.house, text: 'Home'),
                        AppHorizontalDivider(height: 40, color: AppState.appColor.strokeBase, thickness: 1),
                        DrawerItem(
                          onTap: () {
                            controller.fetchUserSettings();
                          },
                          icon: PhosphorIconsRegular.arrowsCounterClockwise,
                          text: 'Refresh App',
                        ),
                        AppHorizontalDivider(height: 40, color: AppState.appColor.strokeBase, thickness: 1),
                        DrawerItem(
                          onTap: () {
                            if (AppState.privacyPolicyUrl.isNotEmpty) {
                              MethodChannelService.openUrl(AppState.privacyPolicyUrl);
                            }
                          },
                          icon: PhosphorIconsRegular.shieldCheck,
                          text: 'Privacy Policy',
                        ),
                        AppHorizontalDivider(height: 40, color: AppState.appColor.strokeBase, thickness: 1),
                        DrawerItem(
                          onTap: () {
                            AppBottomSheet.showConfirmationSheet(
                              title: 'Logout',
                              subTitle: 'Are you sure you want to logout?',
                              primaryButtonText: 'Logout',
                              secondaryButtonText: 'Cancel',
                              onConfirm: () {
                                AppStorage.logOut(showToast: false);
                              },
                            );
                          },
                          icon: PhosphorIconsRegular.signOut,
                          text: 'Logout',
                          color: AppState.appColor.errorDark,
                        ),
                      ],
                    ),
                  ),
                ),
                AppHorizontalDivider(height: 30, color: AppState.appColor.strokeBase, thickness: 1),
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Text(
                    'Version ${AppState.version} (${AppState.buildNumber})',
                    style: AppState.appTextStyle.captionMedium.copyWith(color: AppState.appColor.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          body: Padding(
            padding: EdgeInsets.all(AppState.screenHeight * .05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppButton(
                  height: AppState.screenHeight * .3,
                  isDisabled: !(AppStorage.userSetting?.pickerEnabled ?? true),
                  onPressed: () async {
                    AppState.flowType = FlowType.picker;
                    controller.navigatePickerFlow();
                  },
                  onDisabled: () {
                    AppToast.show(
                      message: 'The picker setting is disabled. Please contact admin',
                      type: ToastType.warning,
                    );
                  },
                  title: 'Picker',
                  fontSize: 30,
                  borderRadius: 30,
                ),
                AppSpacing.custom(height: AppState.screenHeight * .05),
                AppButton(
                  height: AppState.screenHeight * .3,
                  isDisabled: !(AppStorage.userSetting?.checkerEnabled ?? true),
                  onDisabled: () {
                    AppToast.show(
                      message: 'The checker setting is disabled. Please contact admin',
                      type: ToastType.warning,
                    );
                  },
                  onPressed: () {
                    AppState.flowType = FlowType.checker;
                    AppRoutingUtils.toSelectCheckerMethodScreen()?.then((value) => controller.fetchUserSettings());
                  },
                  title: 'Checker',
                  fontSize: 30,
                  borderRadius: 30,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
