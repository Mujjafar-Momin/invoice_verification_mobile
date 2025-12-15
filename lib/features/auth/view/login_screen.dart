import 'package:flutter/gestures.dart';
import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (controller) {
        return Scaffold(
          body: GestureDetector(
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSpacing.h32,
                    const Center(child: AppLogo()),
                    AppSpacing.h32,
                    AppTextField(
                      controller: controller.userNameController,
                      hintText: 'Enter username',
                      title: 'Username',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your username';
                        }
                        return null;
                      },
                    ),
                    AppTextField(
                      controller: controller.passwordController,
                      hintText: 'Enter password',
                      obscureText: controller.isEyeClosed.value,
                      suffix: controller.passwordController.text.isEmpty
                          ? AppSpacing.zero
                          : GestureDetector(
                              onTap: () {
                                controller.isEyeClosed.toggle();
                                controller.update();
                              },
                              child: ImageView(
                                imageData: ImageData(
                                  type: ImageType.icon,
                                  iconData: controller.isEyeClosed.isTrue
                                      ? PhosphorIconsRegular.eyeClosed
                                      : PhosphorIconsRegular.eye,
                                ),
                              ),
                            ),
                      title: 'Password',
                      onChange: (value) {
                        controller.formKey.currentState?.validate();
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    RichText(
                      text: TextSpan(
                        children: [
                          WidgetSpan(
                            child: Checkbox(
                              value: controller.agreeTerms.value,
                              onChanged: (value) {
                                controller.agreeTerms.toggle();
                                controller.update();
                              },
                              activeColor: AppState.appColor.primary,
                              checkColor: AppState.appColor.surfaceLight,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(4)),
                            ),
                            alignment: PlaceholderAlignment.middle,
                          ),
                          TextSpan(
                            text: 'I agree to the ',
                            style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textPrimary),
                          ),
                          TextSpan(
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                if (AppState.privacyPolicyUrl.isNotEmpty) {
                                  MethodChannelService.openUrl(AppState.privacyPolicyUrl);
                                }
                              },
                            text: 'Terms & Policy',
                            style: AppState.appTextStyle.body3Regular.copyWith(
                              color: AppState.appColor.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.h16,
                    AppButton(
                      isLoading: controller.isLoading.value,
                      onPressed: () {
                        controller.login();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
