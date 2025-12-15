import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class InvoiceService {
  /// getInvoices() -> Fetches a list of invoices based on the provided query parameters.
  /// Parameters: {'search': "", 'page': 1, 'page_size': 20, 'priority': 'high'};
  Future<ResInvoiceMaster> getInvoices(JsonPayLoad queryParams) async {
    try {
      final response = await ApiNetwork.getData(
        EndpointConstants.invoices,
        queryParameters: queryParams,
        ResInvoiceBaseMaster.fromJson,
      );
      return response.status == 'success' && response.data != null ? response.data! : ResInvoiceMaster.empty();
    } on Exception catch (e, s) {
      AppLogger.print('InvoiceService()--> getInvoices()-->$e $s');
      return ResInvoiceMaster.empty();
    }
  }

  /// attachTrayWithInvoice() -> Attach tray with invoice picker flow
  Future<TrayInvoiceUpdate> attachTrayWithInvoice({required String invoiceId, required String trayNo}) async {
    try {
      JsonPayLoad body = {"invoice_id": invoiceId};

      final response = await ApiNetwork.putData<TrayInvoiceUpdate>(
        "${EndpointConstants.products}/${EndpointConstants.tray}/$trayNo/${EndpointConstants.invoice}",
        body,
        TrayInvoiceUpdate.fromJson,
      );
      return response;
    } on Exception catch (e, s) {
      AppLogger.print('InvoiceService()--> attachTrayWithInvoice()-->$e $s');
      return TrayInvoiceUpdate();
    }
  }
}
