import 'package:invoice_verification_mobile/core/widgets/app_fields/app_search_dropdown_menu.dart';
import 'package:invoice_verification_mobile/packages.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class ProductMatchScreen extends StatelessWidget {
  const ProductMatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceDetailsController>(
      builder: (controller) {
        return Scaffold(
          appBar: const AllScanAppBar(title: 'Add Product'),
          bottomNavigationBar: SizedBox(
            height: 80,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      onPressed: () {
                        controller.navigateToScanner();
                        Future.delayed(const Duration(milliseconds: 500), () {
                          Get.back();
                        });
                      },
                      backgroundColor: AppState.appColor.transparent,
                      borderColor: AppState.appColor.errorDark,
                      textColor: AppState.appColor.errorDark,
                      title: 'Cancel',
                    ),
                  ),
                  AppSpacing.w16,
                  Expanded(
                    child: AppButton(
                      onPressed: () {
                        controller.onConfirmAddProduct();
                      },
                      title: 'Confirm',
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                if (controller.scannedImageFile != null && controller.scannedImageFile!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(8),
                    child: ImageView(
                      imageData: ImageData(type: ImageType.file, src: controller.scannedImageFile),
                      height: AppState.screenHeight * .2,
                      width: AppState.screenHeight * .2,
                    ),
                  )
                else
                  ImageView(
                    imageData: ImageData(type: ImageType.svg, src: AppImages.noDataFound),
                    height: AppState.screenHeight * .2,
                    width: AppState.screenHeight * .2,
                  ),
                AppSpacing.h16,
                AppSearchDropdownMenu<ResInvoiceProduct>(
                  items: [],
                  bottomSpace: 0,
                  isMandatory: true,
                  isError: false,
                  controller: controller.pBatchNumberController,
                  selectedValue: controller.selectedProduct,
                  searchApi: (v) => controller.searchProductsByBatchNumber(v),
                  title: 'Batch Number',
                  hintText: 'Search by batch number',
                  onCancel: controller.pBatchNumberController.text.isEmpty ? null : () => controller.onClear(),
                  onChanged: (ResInvoiceProduct? value) => controller.onChangedProductMatchScreen(value),
                  labelExtractor: (product) => product.batchNumber,
                ),
                AppTextField(controller: controller.pNameController, hintText: 'Enter product name', title: 'Name'),
                AppTextField(
                  controller: controller.pMfgDateController,
                  hintText: 'Select MFG date',
                  title: 'MFG Date',
                  onTap: () => AppMonthYearPicker.showSheet(
                    title: 'MFG Date',
                    onDateSelected: (date) {
                      Get.back();
                      controller.selectedMfgDate = date;
                      controller.pMfgDateController.text = date.toMonthYearWithDash;
                      controller.update();
                    },
                    initialDateTime: controller.selectedMfgDate,
                  ),
                  readOnly: true,
                  prefix: ImageView(
                    imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.calendarDots),
                  ),
                ),
                AppTextField(
                  controller: controller.pExpiryDateController,
                  hintText: 'Select expiry date',
                  title: 'Expiry Date',
                  onTap: () => AppMonthYearPicker.showSheet(
                    title: 'Expiry Date',
                    initialDateTime: controller.selectedExpiryDate,
                    onDateSelected: (date) {
                      Get.back();
                      controller.selectedExpiryDate = date;
                      controller.pExpiryDateController.text = date.toMonthYearWithDash;
                      controller.update();
                    },
                  ),
                  readOnly: true,
                  prefix: ImageView(
                    imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.calendarDots),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: controller.pMrpController,
                        hintText: 'Enter MRP',
                        title: 'MRP',
                        textInputAction: TextInputAction.next,
                        inputFormatters: [MRPInputFormatter()],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        prefix: ImageView(
                          imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsRegular.currencyInr),
                        ),
                      ),
                    ),
                    AppSpacing.w12,
                    Expanded(
                      child: AppTextField(
                        controller: controller.pQuantityController,
                        hintText: 'Enter quantity',
                        inputFormatters: [OnlyDigitsFormatter()],
                        keyboardType: const TextInputType.numberWithOptions(decimal: false),
                        title: 'Quantity',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
