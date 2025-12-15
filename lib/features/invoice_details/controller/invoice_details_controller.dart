import 'package:get/get_rx/src/rx_workers/utils/debouncer.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart' hide DateUtils;
import 'package:invoice_verification_mobile/packages.dart' hide DateUtils;
import 'package:invoice_verification_mobile/core/utils/date_utils.dart';

class InvoiceDetailsController extends GetxController {
  /// Reactive States
  final isLoading = false.obs;
  final isSyncing = false.obs;
  final isVerified = false.obs;
  final progress = 0.0.obs;
  final totalCount = 0.obs;
  final fetchedCount = 0.obs;

  final int batchSize = 100;

  /// Getters
  bool get isFilterApplied => selectedPriority != null;

  String get storedId => AppStorage.read(AppStorageKeys.invoiceId) ?? '';

  /// Variables
  late ResInvoice invoice;
  ResRackMaster? resRackMaster;
  late ResInvoiceProductMaster resInvoiceProductMaster;
  final List<ResInvoiceProduct> invoiceProductList = [];
  final List<ResInvoiceProduct> fuzzyScannedResults = [];
  final List<InvoicePriority> priorityList = InvoicePriority.values;
  InvoicePriority? selectedPriority;
  String? scannedImageFile;
  ReqScannedResult scannedData = ReqScannedResult();
  ResInvoiceProduct? selectedProduct;
  final changedManualProduct = false.obs;

  /// Controllers
  final searchController = TextEditingController();
  final pBatchNumberController = TextEditingController();
  final pNameController = TextEditingController();
  final pMrpController = TextEditingController();
  final pCategoryController = TextEditingController();
  final pQuantityController = TextEditingController();
  final pMfgDateController = TextEditingController();
  final pExpiryDateController = TextEditingController();
  DateTime selectedMfgDate = DateTime.now();
  DateTime selectedExpiryDate = DateTime.now();

  /// Helpers / Services
  final repository = InvoiceDetailsService();
  final _localDb = AppLocalStorage.instance;
  final _deBouncer = Debouncer(delay: const Duration(milliseconds: 500));

  /// Lifecycle
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['invoice'] is ResInvoice) {
      invoice = args['invoice'];
      resInvoiceProductMaster = ResInvoiceProductMaster.empty();
      init();
    }
    if (args is Map && args['rack_data'] is ResRackMaster) {
      resRackMaster = args['rack_data'] as ResRackMaster;
    }
    startListening();
  }

  @override
  void onClose() {
    searchController.dispose();
    MethodChannelService.instance.stopListening();
    super.onClose();
  }

  /// INITIALIZATION
  Future<void> init() async {
    searchController.clear();
    invoiceProductList.clear();
    update();
    final storedInvoiceId = AppStorage.read(AppStorageKeys.invoiceId);
    final storedFlowType = AppStorage.read(AppStorageKeys.appFlowType) ?? '';
    if (storedInvoiceId != invoice.id || invoice.invoiceNo.isEmpty || storedFlowType != AppState.flowType.name) {
      await AppStorage.write(AppStorageKeys.invoiceId, invoice.id);
      await AppStorage.write(AppStorageKeys.appFlowType, AppState.flowType.name);
      await syncAllProducts();
      return;
    }

    isSyncing(true);
    isLoading(true);
    isVerified(false);

    final localInvoice = await _localDb.getInvoice(invoice.id);
    invoice.status = localInvoice.status;
    update();

    final localProducts = await _localDb.getAllProducts();
    if (localProducts.isNotEmpty) {
      invoiceProductList.addAll(localProducts);
    } else {
      await syncAllProducts();
    }

    isSyncing(false);
    isLoading(false);
    update();
    AppLogger.print('init() --> Loaded ${invoiceProductList.length} products from local DB');
  }

  /// goBack() --> Handles back navigation with unsynced data warning
  void goBack() {
    if (isVerified.isTrue) {
      Get.back();
      return;
    }
    AppBottomSheet.showConfirmationSheet(
      title: 'Unsynced Data Warning',
      subTitle:
          'If you go back now, you’ll lose all scanned data that hasn’t been synced yet.\nPlease sync your data with the server to avoid losing progress.',
      primaryButtonText: 'Yes, Sync Now',
      secondaryButtonText: 'No, Go Back',
      onConfirm: () {
        verifyUpdatedProducts();
        Get.back();
      },
      onClose: () {
        Get.back();
      },
    );
  }

  /// SEARCH LOGIC
  void searchInvoices() {
    _deBouncer.call(() async {
      invoiceProductList.clear();
      final query = searchController.text.trim().toLowerCase();
      isLoading(true);
      final results = query.isEmpty ? await _localDb.getAllProducts() : await _localDb.searchProducts(query);
      invoiceProductList.addAll(results);
      isLoading(false);
      update();
    });
  }

  Future<void> clearSearch() async {
    searchController.clear();
    isLoading(true);
    invoiceProductList.addAll(await _localDb.getAllProducts());
    isLoading(false);
    update();
  }

  /// Update Quantity of a product
  void updateQuantity(ResInvoiceProduct p) {
    _localDb.updateScannedQty(p.productId, p.scannedQty);
    update();
  }

  /// Update product in local DB and update list
  void updateProduct(ResInvoiceProduct p) {
    p.isUpdated = 1;
    _localDb.updateProduct(p);
    final index = invoiceProductList.indexWhere((e) => e.productId == p.productId);
    if (index != -1) {
      invoiceProductList[index] = p;
    } else {
      invoiceProductList.add(p);
    }
    AppLogger.print('updateProduct()-> Updated product ${p.productId} ${p.isUpdated} in local DB and list');
    update();
  }

  void markStatusAndLog(ResInvoiceProduct p, ScanStatus status) {
    if (status != ScanStatus.manual) {
      if (status == ScanStatus.autoMulti || status == ScanStatus.autoConfirm) {
        p.scanStatus = status;
        updateProductStatus(p, status);
      } else {
        p.scanStatus = ScanStatus.success;
        updateProductStatus(p, ScanStatus.success);
      }
    } else {
      p.scanStatus = ScanStatus.manual;
    }
    AppLogger.print('status --->${status.value} : product-->${p.scanStatus}');
    _localDb.insertTransaction(
      ReqTransaction.fromProduct(p, invoice.id, AppState.isPickerFlow ? 'picker_end' : "checker_end"),
    );
    update();
  }

  void updateProductStatus(ResInvoiceProduct p, ScanStatus status) {
    _localDb.updateStatus(p.productId, status.value);
    _localDb.getById(p.productId);
    update();
  }

  /// SYNCING LOGIC
  Future<void> syncAllProducts() async {
    isLoading(true);
    isSyncing(true);
    invoiceProductList.clear();
    progress.value = 0;
    fetchedCount.value = 0;
    totalCount.value = 0;
    update();

    try {
      await _localDb.clearProducts();

      int page = 1;
      bool hasMore = true;

      JsonPayLoad queryParams = {'page': page, 'page_size': batchSize, 'type': AppState.flowType.name};
      if (resRackMaster != null) {
        queryParams['rack_no'] = resRackMaster!.rackNo;
      }

      while (hasMore) {
        final res = await repository.getInvoicesProduct(id: invoice.id, queryParams: queryParams);

        final products = res.data.productList;
        final total = res.data.total;

        if (page == 1) {
          totalCount.value = total;
          if (invoice.invoiceNo.isEmpty) {
            invoice.invoiceNo = res.data.invoice.invoiceNo;
          }
          res.data.invoice.status = AppState.isPickerFlow ? "picking_started" : 'checking_started';
          invoice = res.data.invoice;
          updateInvoiceStatus(isStarted: true);
          update();
          await _localDb.insertInvoice(res.data.invoice);
        }

        if (products.isEmpty) break;

        invoiceProductList.addAll(products);
        await _localDb.insertProducts(products, res.data.invoice.id);

        fetchedCount.value += products.length;
        progress.value = fetchedCount.value / totalCount.value;

        hasMore = fetchedCount.value < totalCount.value;
        page++;
      }

      AppLogger.print(
        'syncAllProducts() --> Sync complete. Total: ${totalCount.value}, Fetched: ${fetchedCount.value}',
      );
    } catch (e, s) {
      AppLogger.print('syncAllProducts() failed --> $e\n$s');
    } finally {
      isSyncing(false);
      isLoading(false);
      update();
    }
  }

  Future<void> startListening() async {
    await MethodChannelService.instance.clearAllScanPreferences();
    await MethodChannelService.instance.saveUpdateQuantityEnabled();
    MethodChannelService.instance.startListening(
      onCaptureResult: (result) async {
        AppLogger.print('Search:: scannedData result-->${result}');
        scannedData = ReqScannedResult();
        scannedData = ReqScannedResult.fromMap(result);
        update();

        String batch = scannedData.batchNumber ?? '';
        String mrp = scannedData.mrp ?? '';
        String expiryDate = scannedData.expiryDate ?? '';

        /// All fields empty then go to manual
        if (batch.isEmpty && (expiryDate.isEmpty || mrp.isEmpty)) {
          await MethodChannelService.instance.closeCameraActivity();
          cleaFields();
          goManualScan();
          return;
        }

        final results = await AppLocalStorage.instance.searchProductByParams(
          batchNumber: batch,
          mrp: mrp,
          expiryDate: expiryDate,
          mfgDate: '',
        );

        AppLogger.print('Search:: scannedData -->$batch :: $mrp :: $expiryDate');

        if (results.isNotEmpty && results.length == 1) {
          final p = results.first;
          if (p.batchNumber.isNotEmpty) {
            markStatusAndLog(p, ScanStatus.success);
            await MethodChannelService.instance.showProductSheet(p.toJson());
          } else {
            if (batch.isNotEmpty) {
              AppLogger.print('Search:: Fuzzy');
              fuzzySearch();
            }
          }
        } else {
          AppLogger.print('Search:: ELSE Fuzzy');
          fuzzySearch();
        }
      },
      onProductVerified: (Map<String, dynamic> p1) {
        AppLogger.print('onProductVerified -->${p1}');
        final product = ResInvoiceProduct.fromJson(p1);
        updateProduct(product);
      },
    );
  }

  /// On Done Fuzzy Product Selection
  Future<void> fuzzyProductSelect(ResInvoiceProduct product) async {
    Get.back();
    product.packageType = scannedData.packageType ?? 'Strip';
    product.scanStatus = (scannedData.scanStatus ?? '').toScanStatus();
    product.fuzzyAdded = 1;
    markStatusAndLog(product, ScanStatus.autoMulti);
    navigateToScanner();
    Future.delayed(const Duration(milliseconds: 500), () async {
      await MethodChannelService.instance.showProductSheet(product.toJson());
    });
  }

  Future<void> fuzzySearch() async {
    final fuzzy = await _localDb.fuzzySearchByBatch(scannedData.batchNumber ?? '');
    AppLogger.print('Search:: fuzzySearch fuzzy --> ${fuzzy.length}');
    if (fuzzy.isNotEmpty && fuzzy.length == 1) {
      final fuzzyP = fuzzy.first;
      await MethodChannelService.instance.closeCameraActivity();
      cleaFields();
      goManualScanWithProduct(fuzzyP);
      return;
    }

    fuzzyScannedResults.clear();
    fuzzyScannedResults.addAll(fuzzy);
    await MethodChannelService.instance.closeCameraActivity();
    cleaFields();
    if (fuzzyScannedResults.isNotEmpty) {
      AppRoutingUtils.toFuzzyResultScreen();
    } else {
      final withoutBatch = await _localDb.searchWithoutBatch(
        mrp: scannedData.mrp ?? '',
        expiryDate: scannedData.expiryDate ?? '',
        mfgDate: '',
      );
      if (withoutBatch.length == 1) {
        goManualScanWithProduct(withoutBatch.first);
      } else {
        goManualScan();
      }
    }
  }

  /// Navigate to Manual Scan Screen
  Future<void> goManualScan() async {
    await MethodChannelService.instance.showToast('Product not found Please try manually.');
    scannedImageFile = scannedData.imagePath ?? '';
    changedManualProduct(false);
    // selectedProduct = ResInvoiceProduct.batchNumber(scannedData.batchNumber ?? '');
    // pMrpController.text = scannedData.mrp ?? '';
    // pExpiryDateController.text = scannedData.expiryDate ?? '';
    // pMfgDateController.text = scannedData.mfgDate ?? '';
    // pQuantityController.text = '1';
    update();
    AppRoutingUtils.toProductMatchScreen();
    return;
  }

  /// Navigate to Manual Scan Screen
  Future<void> goManualScanWithProduct(ResInvoiceProduct p) async {
    await MethodChannelService.instance.showToast('Product not found Please try manually.');
    scannedImageFile = scannedData.imagePath ?? '';
    selectedProduct = p;
    pBatchNumberController.text = p.batchNumber;
    pNameController.text = p.productName;
    pMrpController.text = p.mrp.toString();
    pQuantityController.text = '1';
    pMfgDateController.text = DateUtils.dateFormatMmYy(p.mfgDate);
    pExpiryDateController.text = DateUtils.dateFormatMmYy(p.expiryDate);
    changedManualProduct(false);
    update();
    AppRoutingUtils.toProductMatchScreen();
    return;
  }

  /// Native Scanner Integration
  Future<void> navigateToScanner() async {
    final hasPermission = await AppState.requestCameraPermission();
    if (!hasPermission) {
      AppLogger.print('Camera permission denied');
      AppToast.show(
        message: 'Camera permission is required to scan. Tap to open settings.',
        type: ToastType.error,
        action: GestureDetector(
          onTap: () {
            openAppSettings();
          },
          child: Row(
            children: [
              Text(
                'Open',
                textAlign: TextAlign.center,
                style: AppState.appTextStyle.body2Medium.copyWith(
                  color: AppState.appColor.grey1000,
                  decoration: TextDecoration.underline,
                ),
              ),
              AppSpacing.w2,
              ImageView(
                imageData: ImageData(type: ImageType.icon, iconData: PhosphorIconsBold.arrowSquareOut),
                height: 16,
                width: 16,
              ),
            ],
          ),
        ),
      );
      return;
    }
    try {
      final result = await MethodChannelService.instance.startMedicineScan();
      AppLogger.print('startMedicineScan completed with value: $result');
    } catch (e) {
      AppLogger.print('Error in navigateToScanner: $e');
    }
  }

  /// Update product on server after verification
  Future<void> updateProductOnServer(List<ResInvoiceProduct> productList, {required bool completed}) async {
    try {
      final body = {
        "invoice_id": invoice.id,
        "completed": completed,
        "products": productList
            .map(
              (p) => {
                "product_name": p.productName,
                "product_id": p.productId,
                "scanned_qty": p.scannedQty,
                "shipper_val": p.shipperUom,
                "box_val": p.boxUom,
                "strip_val": p.stripUom,
                "scan_status": p.scanStatus == ScanStatus.manual ? p.scanStatus.value : null,
              },
            )
            .toList(),
      };
      final res = await repository.updateScanProducts(body: body, type: AppState.flowType.name);
      if (res.status == 'success') {
        isVerified(true);
        if (completed) {
          AppToast.show(message: 'Successfully verified all products', type: ToastType.success);
        } else {
          AppToast.show(message: 'Successfully saved all products', type: ToastType.success);
        }
        final manualProducts = invoiceProductList.where((p) => p.scanStatus == ScanStatus.manual).toList();
        if (manualProducts.isNotEmpty) {
          syncAllProducts();
        }
      } else {
        AppToast.show(message: ' Failed to update product on server', type: ToastType.error);
      }
    } catch (e, s) {
      AppLogger.print('updateProductOnServer() failed --> $e\n$s');
      AppToast.show(message: ' Failed to update product on server', type: ToastType.error);
    }
  }

  /// Update product on server after verification
  Future<void> updateTransactionOnServer() async {
    try {
      List<ReqTransaction> transactions = await _localDb.getAllTransactions();
      if (transactions.isEmpty) {
        AppLogger.print('updateTransactionOnServer() --> No transactions to update.');
        return;
      }

      final body = {
        "invoice_id": invoice.id,
        "rack_id": resRackMaster?.id ?? 0,
        "products": transactions
            .map(
              (t) => {
                "timestamp": t.timestamp,
                "operation_type": t.operationType,
                "scan_status": t.scanStatus.value,
                "invoice_product_id": t.invoiceProductId,
                "operation_status": t.operationStatus,
              },
            )
            .toList(),
      };
      final res = await repository.updateTransactions(body: body);
      if (res.status == 'success') {
        isVerified(true);
      }
    } catch (e, s) {
      AppLogger.print('updateProductOnServer() failed --> $e\n$s');
      AppToast.show(message: ' Failed to update product on server', type: ToastType.error);
    }
  }

  Future<void> markAsCompleted() async {
    Get.back(result: 'success');
    await Future.wait([verifyUpdatedProducts(completed: true), updateTransactionOnServer()]);
    await updateInvoiceStatus(isStarted: false);
    await _localDb.clearProducts();
  }

  Future<void> verifyUpdatedProducts({bool completed = false}) async {
    isSyncing(true);
    update();
    final manualProducts = invoiceProductList
        .where((p) => p.scanStatus == ScanStatus.manual && p.isUpdated == 1)
        .toList();
    if (manualProducts.isNotEmpty) {
      await Future.forEach(manualProducts, (element) {
        if (element.productId.isEmpty || element.productId.contains('mobile')) addProductToInvoice(element);
      });
    }
    final products = await _localDb.getAllProducts();
    final updatedProducts = products.where((p) => p.isUpdated == 1).toList();
    await updateProductOnServer(updatedProducts, completed: completed);
    isSyncing(false);
    update();
  }

  /// Search Products by Batch Number
  Future<List<ResInvoiceProduct>> searchProductsByBatchNumber(String batchNumber) async {
    final results = await repository.searchByBatchNumber(batchNumber: batchNumber, invoiceId: invoice.id);
    if (results.data.isEmpty) {
      AppLogger.print('searchProductsByBatchNumber() --> No products found for batch number $batchNumber');
    }
    return results.data;
  }

  /// On Changes Product Match Screen
  void onChangedProductMatchScreen(ResInvoiceProduct? value) {
    selectedProduct = value;
    pNameController.text = value?.productName ?? '';
    pBatchNumberController.text = value?.batchNumber ?? '';
    pMrpController.text = (value?.mrp ?? 0).toString();
    selectedMfgDate = DateUtils.dateTimeFormatDdMmYy(value?.mfgDate ?? '');
    selectedExpiryDate = DateUtils.dateTimeFormatDdMmYy(value?.expiryDate ?? '');
    pMfgDateController.text = DateUtils.dateFormatMmYy(value?.mfgDate ?? '');
    pExpiryDateController.text = DateUtils.dateFormatMmYy((value?.expiryDate ?? ''));
    pQuantityController.text = '1';
    changedManualProduct(true);
    update();
  }

  /// On Clear Product Match Screen
  void onClear() {
    selectedProduct = null;
    update();
  }

  void cleaFields() {
    selectedProduct = null;
    changedManualProduct(false);
    pNameController.clear();
    pBatchNumberController.clear();
    pMrpController.clear();
    pExpiryDateController.clear();
    pMfgDateController.clear();
    pQuantityController.clear();
    selectedMfgDate = DateTime.now();
    selectedExpiryDate = DateTime.now();
    update();
  }

  /// On Confirm
  Future<void> onConfirmAddProduct() async {
    if (pBatchNumberController.text.isEmpty) {
      AppToast.show(message: 'Please enter batch number', type: ToastType.error);
      return;
    } else if (pNameController.text.isEmpty) {
      AppToast.show(message: 'Please enter product name', type: ToastType.error);
      return;
    } else if (pExpiryDateController.text.isEmpty) {
      AppToast.show(message: 'Please select expiry date', type: ToastType.error);
      return;
    } else if (pMrpController.text.isEmpty) {
      AppToast.show(message: 'Please enter MRP', type: ToastType.error);
      return;
    } else if (pQuantityController.text.isEmpty ||
        double.tryParse(pQuantityController.text) == null ||
        int.tryParse(pQuantityController.text)! <= 0) {
      AppToast.show(message: 'Please enter quantity', type: ToastType.error);
      return;
    }

    final product = ResInvoiceProduct(
      productId: selectedProduct?.productId ?? "mobile_${DateTime.now().millisecondsSinceEpoch}",
      productName: pNameController.text.trim(),
      batchNumber: pBatchNumberController.text.trim(),
      mrp: double.tryParse(pMrpController.text.trim()) ?? 0.0,
      expiryDate: pExpiryDateController.text.trim(),
      mfgDate: pMfgDateController.text.trim(),
      actualQty: 0,
      scannedQty: int.tryParse(pQuantityController.text.trim()) ?? 0,
      isUpdated: 1,
      invoiceId: invoice.id,
      barcode1: '',
      barcode2: '',
      boxUom: 0,
      shipperUom: 0,
      stripUom: 0,
      division: '',
      optional1: '',
      optional2: '',
      scanStatus: ScanStatus.defaultStatus,
    );

    if (invoiceProductList.any((p) => p.batchNumber == product.batchNumber || p.productId == product.productId)) {
      final resultProduct = invoiceProductList.firstWhereOrNull(
        (p) => (p.batchNumber == product.batchNumber || p.productId == product.productId) && p.mrp == product.mrp,
      );
      if (resultProduct != null) {
        resultProduct.packageType = scannedData.packageType ?? 'Strip';
        resultProduct.scanStatus = (scannedData.scanStatus ?? '').toScanStatus();
        resultProduct.scannedQty = resultProduct.scannedQty + (int.tryParse(pQuantityController.text.trim()) ?? 0);
        resultProduct.fuzzyAdded = 1;
        if (resultProduct.scannedQty > 0) resultProduct.scannedQty--;
        final status = changedManualProduct.isTrue ? ScanStatus.manual : ScanStatus.autoConfirm;
        final p = resultProduct;
        AppLogger.print('Search:: fuzzySearch Direct Found--> here ${resultProduct.scanStatus} :: $status');
        p.scanStatus = status;
        markStatusAndLog(p, status);
        resultProduct.scanStatus = ScanStatus.autoConfirm;
        final localProduct = await _localDb.getProductsByProductId(resultProduct.productId);
        if (localProduct != null) {
          resultProduct.scanStatus = localProduct.scanStatus;
        }
        updateQuantity(resultProduct);
        navigateToScanner();
        Future.delayed(const Duration(milliseconds: 500), () async {
          await MethodChannelService.instance.showProductSheet(resultProduct.toJson());
        }).then((value) {
          Get.back();
        });
        return;
      }
    }

    product.scanStatus = ScanStatus.manual;
    updateProductStatus(product, ScanStatus.manual);
    markStatusAndLog(product, ScanStatus.manual);
    product.isUpdated = 1;
    await _localDb.insertProduct(product);
    final localProducts = await _localDb.getAllProducts();
    if (localProducts.isNotEmpty) {
      invoiceProductList.clear();
      invoiceProductList.addAll(localProducts);
    } else {
      invoiceProductList.clear();
      await syncAllProducts();
    }
    update();
    Get.back();
  }

  void deleteFromLocale(ResInvoiceProduct p) {
    if (p.productId.isNotEmpty && !p.productId.toLowerCase().startsWith('mobile')) {
      deleteManualProduct(p);
    } else {
      invoiceProductList.removeWhere((element) => element.productId == p.productId);
      _localDb.deleteProduct(p);
      update();
      AppToast.show(message: 'Product deleted successfully!', type: ToastType.success);
    }
  }

  /// Update Status of Invoice
  Future<void> updateInvoiceStatus({required bool isStarted}) async {
    try {
      JsonPayLoad body = {};
      if (AppState.isPickerFlow) {
        body = {
          "picker_start": DateTime.now().millisecondsSinceEpoch,
          "picker_end": DateTime.now().millisecondsSinceEpoch,
          "checker_start": 0,
          "checker_end": 0,
          "packer_start": 0,
          "packer_end": 0,
          "status": isStarted ? "picking_start" : "picking_end",
        };
      } else if (AppState.flowType == FlowType.checker) {
        body = {
          "picker_start": 0,
          "picker_end": 0,
          "checker_start": DateTime.now().millisecondsSinceEpoch,
          "checker_end": DateTime.now().millisecondsSinceEpoch,
          "packer_start": 0,
          "packer_end": 0,
          "status": isStarted ? "checking_start" : "checking_end",
        };
      }
      await repository.updateStatus(invoiceId: invoice.id, body: body);
    } catch (_) {}
  }

  /// Add Product to Invoice
  Future<void> addProductToInvoice(ResInvoiceProduct p) async {
    try {
      JsonPayLoad productData = {
        "action": "add",
        'product_id': '',
        'product_name': p.productName,
        'batch_number': p.batchNumber,
        'mrp': p.mrp,
        'expiry_date': p.expiryDate,
        'actual_qty': p.actualQty,
        'scanned_qty': p.scannedQty,
        'rack_no': resRackMaster?.rackNo ?? 0,
        "scan_status": "manual",
      };
      final response = await repository.addDeleteProductToInvoice(
        invoiceId: invoice.id,
        body: productData,
        type: AppState.flowType.name,
      );
      AppLogger.print('product --> ${response.product}');
      if (response.status == 'success' && response.product != null) {
        final pId = response.product!['id'];
        _localDb.updateProductId(newId: pId, oldId: p.productId);
        update();
      }
    } catch (e, s) {
      AppLogger.print('addProductToInvoice() failed --> $e\n$s');
      AppToast.show(message: ' Failed to update product on server', type: ToastType.error);
    }
  }

  /// Delete Product to Invoice
  Future<void> deleteManualProduct(ResInvoiceProduct p) async {
    try {
      JsonPayLoad productData = {"action": "delete", 'product_id': p.productId, 'product_name': p.productName};

      final response = await repository.addDeleteProductToInvoice(
        invoiceId: invoice.id,
        body: productData,
        type: AppState.flowType.name,
      );

      if (response.status == 'success') {
        invoiceProductList.removeWhere((element) => element.productId == p.productId);
        _localDb.deleteProduct(p);
        update();
        AppToast.show(message: response.message ?? 'Product deleted successfully!', type: ToastType.success);
      } else {
        AppToast.show(message: response.message ?? "Failed to delete product on server", type: ToastType.success);
      }
    } catch (e, s) {
      AppLogger.print('deleteManualProduct() failed --> $e\n$s');
      AppToast.show(message: 'Failed to delete product on server', type: ToastType.error);
    }
  }
}
