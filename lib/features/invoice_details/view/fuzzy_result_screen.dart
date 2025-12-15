import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class FuzzyResultScreen extends StatelessWidget {
  const FuzzyResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceDetailsController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppState.appColor.surfaceAlternate,
          appBar: const AllScanAppBar(title: 'Select Product'),
          body: ListView.separated(
            separatorBuilder: (context, index) => AppSpacing.h16,
            shrinkWrap: true,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(16),
            itemCount: controller.fuzzyScannedResults.length,
            itemBuilder: (context, index) {
              final product = controller.fuzzyScannedResults[index];
              return GestureDetector(
                onTap: () => controller.fuzzyProductSelect(product),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppState.appColor.surfaceLight,
                    borderRadius: BorderRadiusGeometry.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "Product Name: ",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
                          ),
                          Expanded(
                            child: Text(
                              "${product.productName}",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppState.appTextStyle.body2Medium,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.h12,
                      Row(
                        children: [
                          Text(
                            "Batch: ",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
                          ),
                          Expanded(
                            child: Text(
                              "${product.batchNumber}",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppState.appTextStyle.body2Medium,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.h12,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "MRP: ",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
                          ),
                          Text(
                            "₹ ${product.mrp}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppState.appTextStyle.body2Medium,
                          ),
                        ],
                      ),
                      AppSpacing.h12,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Expiry Date: ",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppState.appTextStyle.body3Regular.copyWith(color: AppState.appColor.textSecondary),
                          ),
                          Text(
                            "${product.expiryDate}",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppState.appTextStyle.body2Medium,
                          ),
                          const Spacer(),
                          if (AppStorage.userSetting?.showProductQty ?? false) ...[
                            Text(
                              "Total Qty: ",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppState.appTextStyle.body3Regular.copyWith(
                                color: AppState.appColor.textSecondary,
                              ),
                            ),
                            Text(
                              "${product.actualQty.toInt()}",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppState.appTextStyle.body2Medium,
                            ),
                          ],
                        ],
                      ),
                      AppSpacing.h16,
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
