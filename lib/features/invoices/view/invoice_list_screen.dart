import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class InvoiceListScreen extends StatelessWidget {
  const InvoiceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      builder: (controller) {
        return GestureDetector(
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            appBar: AllScanAppBar(
              onTap: () {
                AppRoutingUtils.offAllHome();
              },
              title: 'Invoices',
              iconData: PhosphorIconsFill.house,
            ),
            backgroundColor: AppState.appColor.surfaceAlternate,
            body: RefreshIndicator(
              onRefresh: () => controller.initPagination(),
              color: AppState.appColor.primary,
              child: Column(
                children: [
                  Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(16),
                    color: AppState.appColor.surfaceLight,
                    child: Row(
                      children: [
                        Expanded(
                          child: AppSearchBar(
                            controller: controller.searchController,
                            onChanged: (v) => controller.searchInvoices(),
                            onCancel: () => controller.clearSearch(),
                            hintText: 'Search invoice by number..',
                          ),
                        ),
                        AppSpacing.w12,
                        GestureDetector(
                          onTap: () => AppDatePickerSheet.showSheet(
                            title: 'Select Date Range',
                            initialDate: DateTime.now(),
                            rangeStart: controller.fromDate,
                            rangeEnd: controller.toDate,
                            enableRange: true,
                            onRangeSelected: (fromDate, toDate) {
                              controller.applyDateFilter(fromDate, toDate);
                            },
                            onReset: () {
                              controller.fromDate = null;
                              controller.toDate = null;
                              controller.update();
                            },
                          ),
                          child: Container(
                            padding: controller.isDateFilterApplied ? const EdgeInsets.all(12) : EdgeInsets.zero,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadiusGeometry.circular(12),
                              border: Border.all(
                                color: controller.isDateFilterApplied
                                    ? AppState.appColor.primary
                                    : AppState.appColor.transparent,
                              ),
                            ),
                            child: ImageView(
                              imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.calendarDots),
                              color: controller.isDateFilterApplied
                                  ? AppState.appColor.primary
                                  : AppState.appColor.iconSecondary,
                              height: 24,
                              width: 24,
                            ),
                          ),
                        ),
                        AppSpacing.w12,
                        GestureDetector(
                          onTap: () {
                            AppBottomSheet.closeSheet(
                              height: AppState.screenHeight * .5,
                              padding: EdgeInsets.zero,
                              child: AppFilterBottomSheet(
                                list: controller.filtersList,
                                onApply: () {
                                  controller.applyFilters();
                                },
                                prevSelected: controller.filtersList.first.selectedFilter,
                                onClear: () {},
                              ),
                            );
                          },
                          child: Container(
                            padding: controller.isFilterApplied ? const EdgeInsets.all(12) : EdgeInsets.zero,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadiusGeometry.circular(12),
                              border: Border.all(
                                color: controller.isFilterApplied
                                    ? AppState.appColor.primary
                                    : AppState.appColor.transparent,
                              ),
                            ),
                            child: ImageView(
                              imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.funnelSimple),
                              color: controller.isFilterApplied
                                  ? AppState.appColor.primary
                                  : AppState.appColor.iconSecondary,
                              height: 24,
                              width: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (controller.invoiceList.isEmpty && controller.isLoading.isTrue) const InvoicesShimmer(),
                  if (controller.invoiceList.isEmpty && controller.isLoading.isFalse)
                    Padding(
                      padding: EdgeInsets.only(top: AppState.screenHeight * .1),
                      child: const NoResultsFound(),
                    ),
                  if (controller.invoiceList.isNotEmpty)
                    Expanded(
                      child: ListView.separated(
                        separatorBuilder: (context, index) => AppSpacing.h8,
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: controller.invoiceList.length,
                        controller: controller.scrollController,
                        padding: const EdgeInsets.all(16) + EdgeInsets.only(bottom: AppState.bottomPadding),
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final invoice = controller.invoiceList[index];
                          return InvoiceTile(
                            invoice: invoice,
                            onTap: () {
                              controller.attachTrayWithInvoice(invoice);
                            },
                            onRefresh: () => controller.initPagination(),
                          );
                        },
                      ),
                    ),
                  if (controller.invoiceList.isNotEmpty && controller.isLoading.isTrue) ...[
                    AppSpacing.h8,
                    CircularProgressIndicator(color: AppState.appColor.primary),
                    AppSpacing.h16,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
