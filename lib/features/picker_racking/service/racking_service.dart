import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

class RackingService {
  /// getRacks() -> Fetches rack data based on the provided query parameters.
  Future<ResBaseRackMaster> getRacks(JsonPayLoad queryParams) async {
    try {
      final response = await ApiNetwork.getData(
        "${EndpointConstants.products}/${EndpointConstants.rack}",
        queryParameters: queryParams,
        ResBaseRackMaster.fromJson,
      );
      return response;
    } on Exception catch (e, s) {
      AppLogger.print('RackingService()--> getRacks()-->$e $s');
      return ResBaseRackMaster.empty();
    }
  }

  /// getInvoiceIdByTray() -> Fetches invoice ID associated with the given tray number.
  Future<TrayInvoiceData> getInvoiceIdByTray(String trayNo) async {
    try {
      final response = await ApiNetwork.getData("${EndpointConstants.products}/$trayNo", TrayInvoiceMaster.fromJson);
      return response.data;
    } on Exception catch (e, s) {
      AppLogger.print('RackingService()--> getInvoiceIdByTray()-->$e $s');
      return TrayInvoiceData.empty();
    }
  }
}
