import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class InvoiceDetailsService {
  /// getInvoicesProduct() -> Fetches products associated with a specific invoice ID based on the provided query parameters.
  /// Parameters: id: invoice ID, {'page': 1, 'page_size': 20};
  Future<ResInvoiceProductMaster> getInvoicesProduct({required String id, required JsonPayLoad queryParams}) async {
    try {
      final response = await ApiNetwork.getData<ResInvoiceProductMaster>(
        "${EndpointConstants.invoices}$id/${EndpointConstants.products}",
        queryParameters: queryParams,
        ResInvoiceProductMaster.fromJson,
      );
      return response.status == 'success' ? response : ResInvoiceProductMaster.empty();
    } on Exception catch (e, s) {
      AppLogger.print('InvoiceService()--> getInvoicesProduct()-->$e $s');
      return ResInvoiceProductMaster.empty();
    }
  }

  /// updateScanProducts() -> Updates the scanned products with the provided body data.
  /// Parameters:
  /// body: id: invoice ID,
  /// 'products': [ { "product_name": "","product_id": "" ,"scanned_qty" : "" ,"shipper_val":"" ,"box_val":"" ,  "strip_val": ""}, ... ];
  Future<ResBaseModel> updateScanProducts({required JsonPayLoad body, required String type}) async {
    try {
      final response = await ApiNetwork.putData<ResBaseModel>(
        "${EndpointConstants.products}/${EndpointConstants.scanQuantity}",
        body,
        ResBaseModel.fromJson,
        queryParameters: {"type": type},
      );
      return response.status == 'success' ? response : ResBaseModel();
    } on Exception catch (e, s) {
      AppLogger.print('InvoiceService()--> updateScanProducts()-->$e $s');
      return ResBaseModel();
    }
  }

  /// updateTransactions() -> Updates the scanned products with the provided body data.
  /// Parameters:
  /// body: id: invoice ID,
  /// body: rack_id: rack ID,
  /// 'products': [ { "invoice_product_id": "","operation_type": "" ,"scan_status" : "" ,"invoice_product_id":"" ,"image":""}, ... ];
  Future<ResBaseModel> updateTransactions({required JsonPayLoad body}) async {
    try {
      final response = await ApiNetwork.postData<ResBaseModel>(
        "${EndpointConstants.invoices}${EndpointConstants.transactions}${EndpointConstants.add}",
        body,
        ResBaseModel.fromJson,
      );
      return response.status == 'success' ? response : ResBaseModel();
    } on Exception catch (e, s) {
      AppLogger.print('InvoiceService()--> updateTransactions()-->$e $s');
      return ResBaseModel();
    }
  }

  /// searchByBatchNumber() -> Searches for products by batch number.
  /// Parameters: batchNumber: The batch number to search for.
  Future<ResMatchProductMaster> searchByBatchNumber({required String batchNumber, required String invoiceId}) async {
    try {
      JsonPayLoad queryParameters = {'batch_number': batchNumber, 'invoice_id': invoiceId, 'page': 1, 'page_size': 7};

      final response = await ApiNetwork.getData<ResMatchProductMaster>(
        "${EndpointConstants.products}/${EndpointConstants.search}${EndpointConstants.batchNo}",
        queryParameters: queryParameters,
        ResMatchProductMaster.fromJson,
      );
      return response;
    } on Exception catch (e, s) {
      AppLogger.print('InvoiceService()--> updateScanProducts()-->$e $s');
      return ResMatchProductMaster.empty();
    }
  }

  /// updateStatus() -> Updates the status of an invoice with the provided body data.
  /// body: { "invoice_id": "", "picker_start": false,"picker_end": false,"checker_start": false, "checker_end": false,"packer_start": false,"packer_end": false, "status": "started" };
  Future<ResBaseModel> updateStatus({required String invoiceId, required JsonPayLoad body}) async {
    try {
      final response = await ApiNetwork.putData<ResBaseModel>(
        "${EndpointConstants.invoices}$invoiceId/${EndpointConstants.invoiceMetadata}",
        body,
        ResBaseModel.fromJson,
      );
      return response;
    } on Exception catch (e, s) {
      AppLogger.print('InvoiceService()--> updateStatus()-->$e $s');
      return ResBaseModel();
    }
  }

  /// addDeleteProductToInvoice() -> Add product if not present manual add
  Future<ResBaseModel> addDeleteProductToInvoice({
    required String invoiceId,
    required String type,
    required JsonPayLoad body,
  }) async {
    try {
      final response = await ApiNetwork.postData<ResBaseModel>(
        "${EndpointConstants.invoices}$invoiceId/${EndpointConstants.product}",
        body,
        ResBaseModel.fromJson,
        queryParameters: {"type": type},
      );
      return response;
    } on Exception catch (e, s) {
      AppLogger.print('InvoiceService()--> addDeleteProductToInvoice()-->$e $s');
      return ResBaseModel();
    }
  }
}
