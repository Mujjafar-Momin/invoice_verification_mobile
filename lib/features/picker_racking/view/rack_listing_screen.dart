import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class RackListingScreen extends StatelessWidget {
  const RackListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RackingController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppState.appColor.surfaceAlternate,
          appBar: const AllScanAppBar(title: 'Select Rack'),
          body: Builder(
            builder: (context) {
              if (controller.rackList.isEmpty && controller.isLoading.isTrue)
                return GridView.builder(
                  itemCount: 10,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemBuilder: (context, index) {
                    return Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                      alignment: Alignment.center,
                      child: const ShimmerWidget(height: double.maxFinite, width: double.maxFinite),
                    );
                  },
                );

              if (controller.rackList.isEmpty && controller.isLoading.isFalse) return const NoResultsFound();
              if (controller.rackList.isNotEmpty)
                return GridView.builder(
                  itemCount: controller.rackList.length,
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemBuilder: (context, index) {
                    final rack = controller.rackList[index];
                    return GestureDetector(
                      onTap: () {
                        AppRoutingUtils.toSelectPickerMethodScreen(rack);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppState.appColor.surfaceLight,
                          border: Border.all(color: AppState.appColor.strokeBase),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text('${rack.rackNo}', style: AppState.appTextStyle.body2Medium),
                      ),
                    );
                  },
                );

              if (controller.rackList.isNotEmpty && controller.isLoading.isTrue)
                return Column(
                  children: [
                    AppSpacing.h8,
                    CircularProgressIndicator(color: AppState.appColor.primary),
                    AppSpacing.h16,
                  ],
                );

              return AppSpacing.zero;
            },
          ),
        );
      },
    );
  }
}
