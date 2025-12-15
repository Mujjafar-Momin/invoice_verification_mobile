import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class InvoiceDetailsScreen extends StatelessWidget {
  const InvoiceDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceDetailsController>(
      builder: (controller) {
        return RefreshIndicator(
          onRefresh: () => controller.init(),
          color: AppState.appColor.primary,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                controller.goBack();
              }
            },
            child: Scaffold(
              backgroundColor: AppState.appColor.surfaceAlternate,
              floatingActionButton: FloatingActionButton(
                backgroundColor: AppState.appColor.primary,
                foregroundColor: AppState.appColor.grey100,
                onPressed: () {
                  controller.navigateToScanner();
                },
                child: ImageView(
                  imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.scan),
                  color: AppState.appColor.grey100,
                ),
              ),
              appBar: AllScanAppBar(
                title: '',
                onTap: () => controller.goBack(),
                actions: [
                  GestureDetector(
                    onTap: () {
                      AppBottomSheet.showConfirmationSheet(
                        onConfirm: () {
                          controller.syncAllProducts();
                        },
                        title: 'Sync Products',
                        subTitle:
                            'Are you sure you want to sync all products for this invoice?\n\nNote: Syncing the data may cause the scanned data to be lost. Please verify everything before proceeding.',
                        primaryButtonText: 'Yes,Sync',
                        secondaryButtonText: 'Cancel',
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: ImageView(
                        imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.arrowsClockwise),
                        color: AppState.appColor.grey100,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      AppRoutingUtils.toManualTrayScanScreen(invoiceId: controller.invoice.id, isNewTray: true);
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: ImageView(
                        imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.plus),
                        color: AppState.appColor.grey100,
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: Container(
                padding: const EdgeInsets.all(16),
                height: 80,
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        onPressed: () {
                          AppBottomSheet.showConfirmationSheet(
                            onConfirm: () {
                              controller.markAsCompleted();
                            },
                            title: 'Mark Verified!',
                            subTitle:
                                'Are you sure you want to mark this invoice as complete?\nThis will upload the scanned data to the server and finalize the invoice as complete.',
                            primaryButtonText: 'Yes,Complete',
                            primaryButtonBackgroundColor: AppState.appColor.primary,
                            primaryButtonTextColor: AppState.appColor.grey100,
                            secondaryButtonText: 'Cancel',
                          );
                        },
                        backgroundColor: AppState.appColor.transparent,
                        borderColor: AppState.appColor.primary,
                        textColor: AppState.appColor.primary,
                        title: 'Verify',
                      ),
                    ),
                    AppSpacing.w16,
                    Expanded(
                      child: AppButton(
                        onPressed: () {
                          controller.verifyUpdatedProducts();
                        },
                        title: 'Save',
                      ),
                    ),
                  ],
                ),
              ),
              body: Column(
                children: [
                  Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.only(right: 16, top: 16, left: 16),
                    decoration: BoxDecoration(color: AppState.appColor.surfaceLight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "Invoice No:",
                              style: AppState.appTextStyle.body2Regular.copyWith(
                                color: AppState.appColor.textSecondary,
                              ),
                            ),
                            Expanded(
                              child: Text(" ${controller.invoice.invoiceNo}", style: AppState.appTextStyle.body2Medium),
                            ),
                          ],
                        ),
                        AppSpacing.h4,
                        Row(
                          children: [
                            Text(
                              "Invoice Status: ",
                              style: AppState.appTextStyle.body2Regular.copyWith(
                                color: AppState.appColor.textSecondary,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                controller.isSyncing.isTrue
                                    ? "-"
                                    : " ${controller.invoice.status.replaceAll('_', '-').capitalizeFirst}",
                                style: AppState.appTextStyle.body2Medium,
                              ),
                            ),
                          ],
                        ),
                        AppSpacing.h4,
                      ],
                    ),
                  ),
                  Container(
                    width: double.maxFinite,
                    color: AppState.appColor.surfaceLight,
                    padding: const EdgeInsets.only(right: 16, top: 8, bottom: 16, left: 16),
                    child: AppSearchBar(
                      controller: controller.searchController,
                      onChanged: (v) => controller.searchInvoices(),
                      onCancel: () => controller.clearSearch(),
                      hintText: 'Search by product name or batch..',
                    ),
                  ),

                  if (controller.isSyncing.isTrue) LinearProgressIndicator(color: AppState.appColor.primary),

                  if (controller.invoiceProductList.isEmpty && controller.isLoading.isTrue)
                    const InvoiceProductShimmer(),

                  if (controller.invoiceProductList.isEmpty && controller.isLoading.isFalse)
                    Padding(
                      padding: EdgeInsets.only(top: AppState.screenHeight * .1),
                      child: const NoResultsFound(),
                    ),

                  if (controller.invoiceProductList.isNotEmpty)
                    Expanded(
                      child: ListView.separated(
                        separatorBuilder: (context, index) => AppSpacing.h12,
                        itemCount: controller.invoiceProductList.length,
                        padding: const EdgeInsets.all(16) + const EdgeInsets.only(bottom: 80),
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final product = controller.invoiceProductList[index];
                          return ProductTile(
                            product: product,
                            onChanged: (value) {
                              product.scannedQty = int.tryParse(value) ?? 0;
                              controller.updateQuantity(product);
                            },
                            onMinus: () {
                              if (product.scannedQty <= 0) return;
                              product.scannedQty--;
                              controller.updateQuantity(product);
                            },
                            onPlus: () {
                              product.scannedQty++;
                              controller.updateQuantity(product);
                            },
                            onDelete: () {
                              controller.deleteFromLocale(product);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
