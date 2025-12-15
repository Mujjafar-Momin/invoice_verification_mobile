import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OnboardingController>(
      builder: (controller) {
        return Scaffold(
          bottomNavigationBar: Container(
            height: 86,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: AppButton(
              onPressed: () => controller.nextPage(),
              padding: EdgeInsets.zero,
              title: controller.currentPage == controller.onboardingData.length - 1 ? "Continue" : "Next",
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: controller.controller,
                  itemCount: controller.onboardingData.length,
                  onPageChanged: (index) {
                    controller.currentPage = index;
                    controller.update();
                  },
                  itemBuilder: (context, index) {
                    final item = controller.onboardingData[index];
                    return Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: AppState.screenWidth * .1),
                            child: ImageView(
                              imageData: ImageData(type: ImageType.svg, src: item.path),
                              width: AppState.screenWidth - 32,
                              height: AppState.screenWidth - 32,
                              fit: BoxFit.cover,
                            ),
                          ),
                          AppSpacing.h32,
                          Text(item.name, style: AppState.appTextStyle.heading1, textAlign: TextAlign.center),
                          AppSpacing.h24,
                          Text(
                            item.value,
                            style: AppState.appTextStyle.body2Medium.copyWith(color: AppState.appColor.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  controller.onboardingData.length,
                  (index) => Obx(() {
                    final item = controller.onboardingData[index];
                    item.isSelected.value = controller.currentPage == index;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: item.isSelected.value ? 12 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: item.isSelected.value ? Colors.blue : Colors.grey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
              AppSpacing.h32,
            ],
          ),
        );
      },
    );
  }
}
